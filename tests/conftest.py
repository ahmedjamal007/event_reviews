"""
Shared pytest fixtures.

The test database is built from the migrations, so the 9 default questions are
already there in every test.
"""

import pytest
from django.contrib.auth import get_user_model
from django.test import Client
from django.utils import timezone

from events.models import Event, Hall
from reviews.models import Answer, Question, Review
from tickets.models import Ticket

User = get_user_model()


@pytest.fixture
def client():
    return Client()


@pytest.fixture
def hall(db):
    # Halls are seeded by a migration; grab the main one.
    return Hall.objects.get(name_ar="القاعة الرئاسية")


@pytest.fixture
def event(hall):
    return Event.objects.create(
        name="فعالية اختبار",
        event_type="wedding",
        hall=hall,
        event_date=timezone.localdate(),
    )


@pytest.fixture
def ticket(event):
    return Ticket.objects.create(event=event, ticket_number="1001", holder_name="ضيف")


@pytest.fixture
def admin_user(db):
    return User.objects.create_user("boss", password="pw", is_staff=True)


@pytest.fixture
def normal_user(db):
    return User.objects.create_user("guest", password="pw")  # is_staff=False


def add_review(ticket, stars=5, recommend=True):
    """Create a full review for a ticket (used to give the dashboard data)."""
    review = Review.objects.create(ticket=ticket)
    for q in Question.objects.filter(is_active=True):
        if q.question_type == "stars":
            Answer.objects.create(review=review, question=q, value_int=stars)
        elif q.question_type == "yes_no":
            Answer.objects.create(review=review, question=q, value_bool=recommend)
        else:
            Answer.objects.create(review=review, question=q, value_text="")
    return review


def valid_form_data():
    """Build a valid answer for every active question."""
    data = {}
    for q in Question.objects.filter(is_active=True):
        if q.question_type == "stars":
            data[f"q_{q.id}"] = "5"
        elif q.question_type == "yes_no":
            data[f"q_{q.id}"] = "yes"
        else:
            data[f"q_{q.id}"] = "نص تجريبي"
    return data
