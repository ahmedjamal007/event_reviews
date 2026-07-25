"""Tests for the public review web flow."""

import pytest
from django.urls import reverse

from reviews.models import Answer, Question, Review

from .conftest import valid_form_data

pytestmark = pytest.mark.django_db


def test_index_loads(client):
    resp = client.get(reverse("reviews:index"))
    assert resp.status_code == 200


def test_index_unknown_ticket_shows_error(client, event):
    resp = client.post(reverse("reviews:index"), {"ticket_number": "9999"})
    assert resp.status_code == 200  # re-rendered, not redirected
    assert "لم يتم العثور" in resp.content.decode()


def test_index_known_ticket_redirects_to_review(client, ticket):
    resp = client.post(reverse("reviews:index"), {"ticket_number": "1001"})
    assert resp.status_code == 302
    assert resp.url == reverse("reviews:review", args=["1001"])


def test_review_form_shows_all_questions(client, ticket):
    resp = client.get(reverse("reviews:review", args=["1001"]))
    assert resp.status_code == 200
    body = resp.content.decode()
    for q in Question.objects.filter(is_active=True):
        assert q.text_ar in body


def test_review_unknown_ticket_is_404(client, event):
    resp = client.get(reverse("reviews:review", args=["nope"]))
    assert resp.status_code == 404


def test_submit_creates_review_and_answers(client, ticket):
    resp = client.post(reverse("reviews:review", args=["1001"]), valid_form_data())
    assert resp.status_code == 302
    assert resp.url == reverse("reviews:thanks", args=["1001"])

    assert Review.objects.filter(ticket=ticket).count() == 1
    # One answer per active question.
    assert Answer.objects.filter(review__ticket=ticket).count() == (
        Question.objects.filter(is_active=True).count()
    )
    ticket.refresh_from_db()
    assert ticket.is_reviewed is True


def test_cannot_review_twice(client, ticket):
    client.post(reverse("reviews:review", args=["1001"]), valid_form_data())
    # Second GET shows the "already reviewed" page.
    resp = client.get(reverse("reviews:review", args=["1001"]))
    assert resp.status_code == 200
    assert "مسبقاً" in resp.content.decode()
    # Second POST does not create another review.
    client.post(reverse("reviews:review", args=["1001"]), valid_form_data())
    assert Review.objects.filter(ticket=ticket).count() == 1


def test_missing_required_answer_is_rejected(client, ticket):
    data = valid_form_data()
    # Remove one required stars answer.
    first_star = Question.objects.filter(question_type="stars").first()
    data.pop(f"q_{first_star.id}")

    resp = client.post(reverse("reviews:review", args=["1001"]), data)
    assert resp.status_code == 200  # re-rendered with an error
    assert "مطلوب" in resp.content.decode()
    assert Review.objects.count() == 0


def test_optional_text_can_be_blank(client, ticket):
    data = valid_form_data()
    text_q = Question.objects.filter(question_type="text").first()
    data[f"q_{text_q.id}"] = ""  # optional -> allowed

    resp = client.post(reverse("reviews:review", args=["1001"]), data)
    assert resp.status_code == 302
    assert Review.objects.count() == 1


def test_closed_event_blocks_review(client, event, ticket):
    event.reviews_open = False
    event.save()
    resp = client.get(reverse("reviews:review", args=["1001"]))
    assert resp.status_code == 200
    assert "مغلق" in resp.content.decode()
    assert Review.objects.count() == 0


def test_invalid_star_value_rejected(client, ticket):
    data = valid_form_data()
    star_q = Question.objects.filter(question_type="stars").first()
    data[f"q_{star_q.id}"] = "9"  # out of range

    resp = client.post(reverse("reviews:review", args=["1001"]), data)
    assert resp.status_code == 200
    assert Review.objects.count() == 0
