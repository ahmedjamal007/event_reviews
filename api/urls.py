from django.urls import include, path
from rest_framework.routers import DefaultRouter

from .views import (
    DashboardSummaryView,
    EventViewSet,
    HallViewSet,
    LoginView,
    MeView,
    TicketViewSet,
)

app_name = "api"

router = DefaultRouter()
router.register("events", EventViewSet, basename="event")
router.register("tickets", TicketViewSet, basename="ticket")
router.register("halls", HallViewSet, basename="hall")

urlpatterns = [
    path("login/", LoginView.as_view(), name="login"),
    path("me/", MeView.as_view(), name="me"),
    path("dashboard/summary/", DashboardSummaryView.as_view(), name="dashboard-summary"),
    path("", include(router.urls)),
]
