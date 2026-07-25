"""
The numbers behind the mobile admin dashboard.

Everything is computed by the database (Count / Avg grouped), not by looping
in Python, so it stays fast even with lots of reviews.
"""

from django.db.models import Avg, Count

from events.models import Event
from reviews.models import Answer, Question, Review
from tickets.models import Ticket


def _round(value, digits=2):
    return round(value, digits) if value is not None else None


def overall_summary():
    """
    A single snapshot for the dashboard home screen:
      * totals (events, tickets, reviews)
      * overall average rating and response rate
      * how many people recommend the hall
      * a 1..5 star distribution (for a bar chart)
      * a per-event list with each event's own numbers
    """
    total_events = Event.objects.count()
    total_tickets = Ticket.objects.count()
    total_reviews = Review.objects.count()

    # Overall average rating = average of every stars answer.
    star_answers = Answer.objects.filter(
        question__question_type=Question.QuestionType.STARS
    )
    overall_average = star_answers.aggregate(avg=Avg("value_int"))["avg"]

    # Star distribution 1..5 (one grouped query).
    distribution = {str(i): 0 for i in range(1, 6)}
    for row in star_answers.values("value_int").annotate(count=Count("id")):
        if row["value_int"] is not None:
            distribution[str(row["value_int"])] = row["count"]

    # Recommend rate = % of yes/no answers that were "yes".
    yn = Answer.objects.filter(
        question__question_type=Question.QuestionType.YES_NO
    )
    yn_total = yn.count()
    yn_yes = yn.filter(value_bool=True).count()
    recommend_rate = _round(100 * yn_yes / yn_total, 1) if yn_total else None

    return {
        "totals": {
            "events": total_events,
            "tickets": total_tickets,
            "reviews": total_reviews,
        },
        "overall_average_rating": _round(overall_average),
        "response_rate": _round(total_reviews / total_tickets, 3) if total_tickets else 0.0,
        "recommend_rate": recommend_rate,
        "star_distribution": distribution,
        "events": _per_event_stats(),
    }


def _per_event_stats():
    """One row per event with its ticket/review counts and average rating.

    Done in two queries total (no N+1): one for counts, one for average
    ratings, then merged in Python.
    """
    events = Event.objects.select_related("hall").annotate(
        tickets_count=Count("tickets", distinct=True),
        reviews_count=Count("tickets__review", distinct=True),
    ).order_by("-event_date")

    # Average stars per event, keyed by event id.
    avg_by_event = {
        row["review__ticket__event"]: row["avg"]
        for row in Answer.objects.filter(
            question__question_type=Question.QuestionType.STARS
        )
        .values("review__ticket__event")
        .annotate(avg=Avg("value_int"))
    }

    rows = []
    for event in events:
        rate = (
            _round(event.reviews_count / event.tickets_count, 3)
            if event.tickets_count
            else 0.0
        )
        rows.append(
            {
                "id": event.id,
                "name": event.name,
                "event_type": event.get_event_type_display(),
                "hall_name": event.hall.name_ar if event.hall else None,
                "hall_capacity": event.hall.capacity if event.hall else None,
                "event_date": event.event_date,
                "reviews_open": event.reviews_open,
                "tickets_count": event.tickets_count,
                "reviews_count": event.reviews_count,
                "response_rate": rate,
                "average_rating": _round(avg_by_event.get(event.id)),
            }
        )
    return rows
