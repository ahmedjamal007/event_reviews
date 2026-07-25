"""
Top-level URL routing.

  /         -> the public review web app (type ticket number, leave a review)
  /api/     -> the admin mobile app API (JSON + token login)
  /admin/   -> Django admin (staff manage events, tickets, questions, reviews)
"""

from django.contrib import admin
from django.urls import include, path

urlpatterns = [
    path("admin/", admin.site.urls),
    path("api/", include("api.urls")),
    path("", include("reviews.urls")),
]
