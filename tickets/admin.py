from django.contrib import admin

from .models import Ticket


@admin.register(Ticket)
class TicketAdmin(admin.ModelAdmin):
    list_display = ("ticket_number", "event", "holder_name", "is_reviewed")
    list_filter = ("event",)
    search_fields = ("ticket_number", "holder_name")

    @admin.display(boolean=True, description="تم التقييم")
    def is_reviewed(self, obj):
        return obj.is_reviewed
