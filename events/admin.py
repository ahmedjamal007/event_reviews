from django.contrib import admin

from .models import Event, Hall


@admin.register(Hall)
class HallAdmin(admin.ModelAdmin):
    list_display = ("name_ar", "floor", "capacity", "is_active")
    list_filter = ("is_active",)
    search_fields = ("name_ar",)


@admin.register(Event)
class EventAdmin(admin.ModelAdmin):
    list_display = ("name", "event_type", "hall", "event_date", "reviews_open")
    list_filter = ("event_type", "reviews_open", "hall")
    search_fields = ("name",)
