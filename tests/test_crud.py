"""Tests for the events + tickets CRUD API (and hall capacity rules)."""

import pytest
from django.urls import reverse
from rest_framework.test import APIClient

from events.models import Event, Hall
from tickets.models import Ticket

pytestmark = pytest.mark.django_db


@pytest.fixture
def api(admin_user):
    client = APIClient()
    client.force_authenticate(admin_user)
    return client


# --- halls ---

def test_halls_are_listed_with_capacity(api):
    resp = api.get(reverse("api:hall-list"))
    assert resp.status_code == 200
    names = {h["name_ar"]: h["capacity"] for h in resp.json()}
    assert names["القاعة الرئاسية"] == 2000  # from Wikipedia
    assert len(names) >= 12


def test_halls_require_auth():
    resp = APIClient().get(reverse("api:hall-list"))
    assert resp.status_code in (401, 403)


# --- events CRUD ---

def test_create_event(api, hall):
    resp = api.post(
        reverse("api:event-list"),
        {"name": "مؤتمر", "event_type": "conference", "hall": hall.id, "event_date": "2026-08-01"},
    )
    assert resp.status_code == 201
    assert resp.json()["hall_name"] == hall.name_ar
    assert Event.objects.filter(name="مؤتمر").exists()


def test_create_event_requires_hall(api):
    resp = api.post(
        reverse("api:event-list"),
        {"name": "بلا قاعة", "event_type": "other", "event_date": "2026-08-01"},
    )
    assert resp.status_code == 400
    assert "hall" in resp.json()


def test_edit_event(api, event):
    resp = api.patch(reverse("api:event-detail", args=[event.id]), {"reviews_open": False})
    assert resp.status_code == 200
    event.refresh_from_db()
    assert event.reviews_open is False


def test_delete_event(api, event):
    resp = api.delete(reverse("api:event-detail", args=[event.id]))
    assert resp.status_code == 204
    assert not Event.objects.filter(id=event.id).exists()


# --- tickets CRUD + capacity ---

def test_create_ticket(api, event):
    resp = api.post(
        reverse("api:ticket-list"),
        {"event": event.id, "ticket_number": "5001", "holder_name": "أحمد"},
    )
    assert resp.status_code == 201
    assert Ticket.objects.filter(ticket_number="5001").exists()


def test_duplicate_ticket_number_rejected(api, event):
    Ticket.objects.create(event=event, ticket_number="5002")
    resp = api.post(
        reverse("api:ticket-list"), {"event": event.id, "ticket_number": "5002"}
    )
    assert resp.status_code == 400


def test_ticket_capacity_enforced(api):
    tiny = Hall.objects.create(name_ar="قاعة صغيرة", capacity=1)
    event = Event.objects.create(
        name="حدث صغير", event_type="other", hall=tiny, event_date="2026-08-01"
    )
    first = api.post(
        reverse("api:ticket-list"), {"event": event.id, "ticket_number": "1"}
    )
    assert first.status_code == 201
    # Hall seats only 1 -> the second ticket is rejected.
    second = api.post(
        reverse("api:ticket-list"), {"event": event.id, "ticket_number": "2"}
    )
    assert second.status_code == 400
    assert Ticket.objects.filter(event=event).count() == 1


def test_bulk_generate_tickets(api, event):
    resp = api.post(
        reverse("api:ticket-bulk"), {"event": event.id, "start": 6001, "end": 6010}
    )
    assert resp.status_code == 201
    assert resp.json()["created_count"] == 10
    assert Ticket.objects.filter(event=event).count() == 10

    # Running again skips the ones that already exist.
    again = api.post(
        reverse("api:ticket-bulk"), {"event": event.id, "start": 6001, "end": 6012}
    )
    assert again.json()["created_count"] == 2
    assert again.json()["skipped_existing"] == 10


def test_bulk_respects_capacity(api):
    tiny = Hall.objects.create(name_ar="قاعة محدودة", capacity=5)
    event = Event.objects.create(
        name="حدث", event_type="other", hall=tiny, event_date="2026-08-01"
    )
    resp = api.post(
        reverse("api:ticket-bulk"), {"event": event.id, "start": 1, "end": 10}
    )
    assert resp.status_code == 400  # 10 > capacity 5
