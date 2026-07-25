"""Tests for the admin mobile app API (token login + dashboard summary)."""

import pytest
from django.urls import reverse
from rest_framework.test import APIClient

from tickets.models import Ticket

from .conftest import add_review

pytestmark = pytest.mark.django_db


@pytest.fixture
def api():
    return APIClient()


def test_login_returns_token_for_staff(api, admin_user):
    resp = api.post(reverse("api:login"), {"username": "boss", "password": "pw"})
    assert resp.status_code == 200
    assert resp.json()["token"]
    assert resp.json()["user"]["username"] == "boss"


def test_login_wrong_password_fails(api, admin_user):
    resp = api.post(reverse("api:login"), {"username": "boss", "password": "nope"})
    assert resp.status_code == 400


def test_login_rejects_non_staff(api, normal_user):
    resp = api.post(reverse("api:login"), {"username": "guest", "password": "pw"})
    assert resp.status_code == 403


def test_dashboard_requires_auth(api):
    resp = api.get(reverse("api:dashboard-summary"))
    assert resp.status_code in (401, 403)


def test_dashboard_summary_numbers(api, admin_user, event):
    # 5 tickets, 2 reviewed with 5 stars + recommend=yes.
    tickets = [
        Ticket.objects.create(event=event, ticket_number=str(2000 + i))
        for i in range(5)
    ]
    add_review(tickets[0], stars=5, recommend=True)
    add_review(tickets[1], stars=5, recommend=True)

    api.force_authenticate(admin_user)
    resp = api.get(reverse("api:dashboard-summary"))
    assert resp.status_code == 200
    data = resp.json()

    assert data["totals"]["tickets"] == 5
    assert data["totals"]["reviews"] == 2
    assert data["overall_average_rating"] == 5.0
    assert data["response_rate"] == 0.4          # 2 / 5
    assert data["recommend_rate"] == 100.0
    assert data["star_distribution"]["5"] == 7 * 2  # 7 stars questions x 2 reviews

    # Per-event row is present with its own numbers.
    row = next(e for e in data["events"] if e["id"] == event.id)
    assert row["tickets_count"] == 5
    assert row["reviews_count"] == 2
    assert row["average_rating"] == 5.0


def test_token_works_end_to_end(api, admin_user):
    login = api.post(reverse("api:login"), {"username": "boss", "password": "pw"})
    token = login.json()["token"]

    api.credentials(HTTP_AUTHORIZATION="Token " + token)
    me = api.get(reverse("api:me"))
    assert me.status_code == 200
    assert me.json()["username"] == "boss"
