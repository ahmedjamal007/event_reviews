from django.urls import path

from . import views

app_name = "reviews"

urlpatterns = [
    path("", views.index, name="index"),
    path("review/<str:ticket_number>/", views.review, name="review"),
    path("review/<str:ticket_number>/thanks/", views.thanks, name="thanks"),
]
