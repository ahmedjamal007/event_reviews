"""
The public review flow — plain server-rendered HTML pages, no login.

  index    -> type your ticket number
  review   -> the review form for that ticket (GET), submit it (POST)
  thanks   -> "thank you" page after submitting
"""

from django.contrib import messages
from django.db import IntegrityError, transaction
from django.shortcuts import get_object_or_404, redirect, render

from tickets.models import Ticket

from .models import Answer, Question, Review


def index(request):
    """Landing page: the guest types their ticket number to start."""
    if request.method == "POST":
        number = (request.POST.get("ticket_number") or "").strip()
        if not number:
            messages.error(request, "الرجاء إدخال رقم التذكرة.")
        elif not Ticket.objects.filter(ticket_number=number).exists():
            messages.error(request, "لم يتم العثور على هذه التذكرة. تأكد من الرقم.")
        else:
            return redirect("reviews:review", ticket_number=number)
    return render(request, "reviews/index.html")


def review(request, ticket_number):
    """Show the review form for a ticket, and handle its submission."""
    ticket = get_object_or_404(
        Ticket.objects.select_related("event"), ticket_number=ticket_number
    )

    # A ticket can only be reviewed once.
    if ticket.is_reviewed:
        return render(request, "reviews/already_reviewed.html", {"ticket": ticket})

    # Admin may have closed reviews for this event.
    if not ticket.event.reviews_open:
        return render(request, "reviews/closed.html", {"ticket": ticket})

    questions = list(Question.objects.filter(is_active=True))

    if request.method == "POST":
        answers, errors = _read_answers(request.POST, questions)
        if errors:
            _decorate(questions, errors, request.POST)
            return render(
                request, "reviews/review_form.html",
                {"ticket": ticket, "questions": questions},
            )
        try:
            _save_review(ticket, answers)
        except IntegrityError:
            # Someone submitted the same ticket at the same moment.
            return render(request, "reviews/already_reviewed.html", {"ticket": ticket})
        return redirect("reviews:thanks", ticket_number=ticket.ticket_number)

    _decorate(questions, errors={}, submitted={})
    return render(
        request, "reviews/review_form.html",
        {"ticket": ticket, "questions": questions},
    )


def thanks(request, ticket_number):
    ticket = get_object_or_404(Ticket, ticket_number=ticket_number)
    return render(request, "reviews/thanks.html", {"ticket": ticket})


# --------------------------------------------------------------------------
# Helpers
# --------------------------------------------------------------------------

def _decorate(questions, errors, submitted):
    """Attach the error message and the previously-typed value to each question
    so the template can show them without indexing a dict by a variable."""
    for q in questions:
        q.error = errors.get(q.id, "")
        q.submitted_value = (submitted.get(f"q_{q.id}") or "")


def _read_answers(post_data, questions):
    """
    Turn the submitted form into a list of unsaved Answer objects.
    Returns (answers, errors) where errors maps question.id -> message.
    """
    answers = []
    errors = {}

    for q in questions:
        raw = (post_data.get(f"q_{q.id}") or "").strip()

        if not raw:
            if q.is_required:
                errors[q.id] = "هذا السؤال مطلوب."
            continue

        if q.question_type == Question.QuestionType.STARS:
            if raw.isdigit() and 1 <= int(raw) <= 5:
                answers.append(Answer(question=q, value_int=int(raw)))
            else:
                errors[q.id] = "الرجاء اختيار تقييم من 1 إلى 5."

        elif q.question_type == Question.QuestionType.YES_NO:
            if raw in ("yes", "no"):
                answers.append(Answer(question=q, value_bool=(raw == "yes")))
            else:
                errors[q.id] = "الرجاء اختيار نعم أو لا."

        else:  # TEXT
            answers.append(Answer(question=q, value_text=raw))

    return answers, errors


@transaction.atomic
def _save_review(ticket, answers):
    """Create the review and all its answers together (all-or-nothing)."""
    review = Review.objects.create(ticket=ticket)
    for answer in answers:
        answer.review = review
    Answer.objects.bulk_create(answers)
    return review
