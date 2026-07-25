from rest_framework import serializers

from events.models import Event, Hall
from tickets.models import Ticket


class HallSerializer(serializers.ModelSerializer):
    class Meta:
        model = Hall
        fields = ["id", "name_ar", "floor", "capacity", "is_active"]


class EventSerializer(serializers.ModelSerializer):
    # Every event must be given a hall (required even though the DB allows null).
    hall = serializers.PrimaryKeyRelatedField(
        queryset=Hall.objects.filter(is_active=True)
    )
    # Handy read-only extras for the app.
    hall_name = serializers.CharField(source="hall.name_ar", read_only=True)
    hall_capacity = serializers.IntegerField(source="hall.capacity", read_only=True)
    event_type_label = serializers.CharField(
        source="get_event_type_display", read_only=True
    )
    tickets_count = serializers.IntegerField(source="tickets.count", read_only=True)

    class Meta:
        model = Event
        fields = [
            "id",
            "name",
            "event_type",
            "event_type_label",
            "hall",
            "hall_name",
            "hall_capacity",
            "event_date",
            "reviews_open",
            "tickets_count",
            "created_at",
        ]
        read_only_fields = ["created_at"]


class TicketSerializer(serializers.ModelSerializer):
    event_name = serializers.CharField(source="event.name", read_only=True)
    is_reviewed = serializers.BooleanField(read_only=True)

    class Meta:
        model = Ticket
        fields = [
            "id",
            "event",
            "event_name",
            "ticket_number",
            "holder_name",
            "is_reviewed",
            "created_at",
        ]
        read_only_fields = ["created_at"]

    def validate(self, attrs):
        # Don't hand out more tickets than the hall can seat.
        event = attrs.get("event") or getattr(self.instance, "event", None)
        if event and event.hall and event.hall.capacity and self.instance is None:
            if event.tickets.count() >= event.hall.capacity:
                raise serializers.ValidationError(
                    f"القاعة ({event.hall.name_ar}) وصلت إلى سعتها القصوى "
                    f"({event.hall.capacity} تذكرة)."
                )
        return attrs


class BulkTicketSerializer(serializers.Serializer):
    """Generate a range of tickets at once, e.g. numbers 1001..1300."""

    event = serializers.PrimaryKeyRelatedField(queryset=Event.objects.all())
    start = serializers.IntegerField(min_value=0)
    end = serializers.IntegerField(min_value=0)

    def validate(self, attrs):
        if attrs["end"] < attrs["start"]:
            raise serializers.ValidationError("end must be greater than or equal to start.")
        event = attrs["event"]
        count = attrs["end"] - attrs["start"] + 1
        hall = event.hall
        if hall and hall.capacity:
            if event.tickets.count() + count > hall.capacity:
                raise serializers.ValidationError(
                    f"هذا العدد يتجاوز سعة القاعة ({hall.name_ar}: {hall.capacity})."
                )
        return attrs
