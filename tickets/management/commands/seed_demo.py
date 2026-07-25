"""
Create demo data so you can try the site immediately:

    python manage.py seed_demo

It makes:
  * an admin login for the Django admin site:  admin / admin12345
  * one demo event (today)
  * 20 tickets numbered 1001..1020
  * a few submitted reviews (so the admin has something to look at)
"""

import random

from django.contrib.auth import get_user_model
from django.core.management.base import BaseCommand
from django.utils import timezone

from events.models import Event, Hall
from reviews.models import Answer, Question, Review
from tickets.models import Ticket

User = get_user_model()


class Command(BaseCommand):
    help = "Create demo data for the Friendship Hall review site."

    def handle(self, *args, **options):
        # Admin login for /admin/
        if not User.objects.filter(username="admin").exists():
            User.objects.create_superuser("admin", "", "admin12345")

        hall = Hall.objects.order_by("-capacity").first()  # القاعة الرئاسية
        event, _ = Event.objects.get_or_create(
            name="حفل زفاف تجريبي",
            defaults={
                "event_type": "wedding",
                "hall": hall,
                "event_date": timezone.localdate(),
            },
        )

        tickets = []
        for i in range(20):
            ticket, _ = Ticket.objects.get_or_create(
                ticket_number=str(1001 + i),
                defaults={"event": event, "holder_name": f"ضيف {i + 1}"},
            )
            tickets.append(ticket)

        self._make_reviews(tickets[:8])

        self.stdout.write(self.style.SUCCESS("Demo data ready."))
        self.stdout.write(f"  Event id:   {event.id}")
        self.stdout.write("  Admin site: /admin/  (admin / admin12345)")
        self.stdout.write("  Try ticket numbers 1001..1020 on the home page.")

    def _make_reviews(self, tickets):
        questions = list(Question.objects.filter(is_active=True))
        for ticket in tickets:
            if ticket.is_reviewed:
                continue
            review = Review.objects.create(ticket=ticket)
            for q in questions:
                if q.question_type == "stars":
                    Answer.objects.create(review=review, question=q, value_int=random.randint(3, 5))
                elif q.question_type == "yes_no":
                    Answer.objects.create(review=review, question=q, value_bool=random.random() > 0.3)
                else:
                    Answer.objects.create(
                        review=review, question=q,
                        value_text=random.choice(["", "شكراً لكم", "كل شيء رائع"]),
                    )
