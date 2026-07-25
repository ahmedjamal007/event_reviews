"""
The admin mobile app API.

Flow:
  1. POST /api/login/  with username + password  -> get a token
  2. Send that token on every other request:
       Authorization: Token <the-token>
  3. GET /api/dashboard/summary/  -> the numbers for the home screen
"""

from django.db import transaction
from rest_framework import viewsets
from rest_framework.authtoken.models import Token
from rest_framework.authtoken.views import ObtainAuthToken
from rest_framework.decorators import action
from rest_framework.permissions import AllowAny
from rest_framework.response import Response
from rest_framework.views import APIView

from events.models import Event, Hall
from tickets.models import Ticket

from .aggregations import overall_summary
from .serializers import (
    BulkTicketSerializer,
    EventSerializer,
    HallSerializer,
    TicketSerializer,
)


def _user_info(user):
    return {
        "id": user.id,
        "username": user.username,
        "full_name": user.get_full_name() or user.username,
        "is_superuser": user.is_superuser,
    }


class LoginView(ObtainAuthToken):
    """Exchange username + password for an auth token. Staff only."""

    permission_classes = [AllowAny]
    authentication_classes = []  # logging in doesn't require being logged in

    def post(self, request, *args, **kwargs):
        serializer = self.serializer_class(
            data=request.data, context={"request": request}
        )
        serializer.is_valid(raise_exception=True)
        user = serializer.validated_data["user"]

        # Only staff (admins) may use the dashboard.
        if not user.is_staff:
            return Response(
                {"detail": "هذا الحساب غير مصرح له بالدخول إلى لوحة التحكم."},
                status=403,
            )

        token, _ = Token.objects.get_or_create(user=user)
        return Response({"token": token.key, "user": _user_info(user)})


class MeView(APIView):
    """GET /api/me/ -> who is logged in."""

    def get(self, request):
        return Response(_user_info(request.user))


class DashboardSummaryView(APIView):
    """GET /api/dashboard/summary/ -> overall dashboard numbers."""

    def get(self, request):
        return Response(overall_summary())


class HallViewSet(viewsets.ReadOnlyModelViewSet):
    """
    Read-only list of halls (so the app can show a hall picker with capacities).
    Halls come from the venue's official data; edit them in the Django admin.
    """

    queryset = Hall.objects.all()
    serializer_class = HallSerializer


class EventViewSet(viewsets.ModelViewSet):
    """Full CRUD for events: /api/events/"""

    serializer_class = EventSerializer

    def get_queryset(self):
        return Event.objects.select_related("hall").order_by("-event_date")


class TicketViewSet(viewsets.ModelViewSet):
    """Full CRUD for tickets: /api/tickets/  (filter with ?event=<id>)"""

    serializer_class = TicketSerializer

    def get_queryset(self):
        qs = Ticket.objects.select_related("event").order_by("ticket_number")
        event_id = self.request.query_params.get("event")
        if event_id:
            qs = qs.filter(event_id=event_id)
        return qs

    @action(detail=False, methods=["post"])
    def bulk(self, request):
        """
        POST /api/tickets/bulk/  body: {event, start, end}
        Generate a whole numbered range of tickets at once. Numbers that already
        exist are skipped, so it's safe to run again.
        """
        serializer = BulkTicketSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        data = serializer.validated_data
        event = data["event"]

        existing = set(
            Ticket.objects.filter(
                ticket_number__in=[str(n) for n in range(data["start"], data["end"] + 1)]
            ).values_list("ticket_number", flat=True)
        )
        new_tickets = [
            Ticket(event=event, ticket_number=str(n))
            for n in range(data["start"], data["end"] + 1)
            if str(n) not in existing
        ]
        with transaction.atomic():
            Ticket.objects.bulk_create(new_tickets)

        return Response(
            {"created_count": len(new_tickets), "skipped_existing": len(existing)},
            status=201,
        )
