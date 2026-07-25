"""
Django settings for the Friendship Hall (قاعة الصداقة) event-review web app.

This is a LOCAL PROTOTYPE:
  * Database is Django's built-in SQLite (a single file, db.sqlite3) — no setup.
  * The review pages are plain server-rendered HTML styled with Tailwind
    (loaded from a CDN, so there is no Node/npm build step).
  * Just run:  python manage.py migrate  &&  python manage.py runserver
"""

import os
from pathlib import Path

# Project root (the folder containing manage.py).
BASE_DIR = Path(__file__).resolve().parent.parent


# --------------------------------------------------------------------------
# Core
# --------------------------------------------------------------------------

SECRET_KEY = os.environ.get(
    "DJANGO_SECRET_KEY",
    "dev-only-insecure-secret-key-change-me-before-any-real-deployment",
)

DEBUG = os.environ.get("DJANGO_DEBUG", "True") == "True"

# 10.0.2.2 is how the Android emulator reaches this PC's localhost, so the
# mobile app can talk to `runserver 0.0.0.0:8000` out of the box.
ALLOWED_HOSTS = os.environ.get(
    "DJANGO_ALLOWED_HOSTS", "localhost,127.0.0.1,10.0.2.2"
).split(",")


INSTALLED_APPS = [
    "django.contrib.admin",
    "django.contrib.auth",
    "django.contrib.contenttypes",
    "django.contrib.sessions",
    "django.contrib.messages",
    "django.contrib.staticfiles",
    # Admin mobile app API
    "rest_framework",
    "rest_framework.authtoken",
    # Our apps
    "events",
    "tickets",
    "reviews",
    "api",
]

MIDDLEWARE = [
    "django.middleware.security.SecurityMiddleware",
    "django.contrib.sessions.middleware.SessionMiddleware",
    "django.middleware.common.CommonMiddleware",
    "django.middleware.csrf.CsrfViewMiddleware",
    "django.contrib.auth.middleware.AuthenticationMiddleware",
    "django.contrib.messages.middleware.MessageMiddleware",
    "django.middleware.clickjacking.XFrameOptionsMiddleware",
]

ROOT_URLCONF = "sadaqa_reviews.urls"

TEMPLATES = [
    {
        "BACKEND": "django.template.backends.django.DjangoTemplates",
        # Project-wide templates live in the top-level "templates" folder.
        "DIRS": [BASE_DIR / "templates"],
        "APP_DIRS": True,
        "OPTIONS": {
            "context_processors": [
                "django.template.context_processors.request",
                "django.contrib.auth.context_processors.auth",
                "django.contrib.messages.context_processors.messages",
            ],
        },
    },
]

WSGI_APPLICATION = "sadaqa_reviews.wsgi.application"


# --------------------------------------------------------------------------
# Database — built-in SQLite, no external service needed
# --------------------------------------------------------------------------

DATABASES = {
    "default": {
        "ENGINE": "django.db.backends.sqlite3",
        "NAME": BASE_DIR / "db.sqlite3",
    }
}

AUTH_PASSWORD_VALIDATORS = [
    {"NAME": "django.contrib.auth.password_validation.MinimumLengthValidator"},
]


# --------------------------------------------------------------------------
# Internationalization / time
# --------------------------------------------------------------------------

LANGUAGE_CODE = "ar"  # the review pages are Arabic
TIME_ZONE = os.environ.get("TIME_ZONE", "Africa/Khartoum")
USE_I18N = True
USE_TZ = True


# --------------------------------------------------------------------------
# Static files
# --------------------------------------------------------------------------

STATIC_URL = "static/"

DEFAULT_AUTO_FIELD = "django.db.models.BigAutoField"

# --------------------------------------------------------------------------
# Django REST Framework — the admin mobile app API
# --------------------------------------------------------------------------
# The mobile app logs in once with username/password and gets a token, then
# sends that token on every request:  Authorization: Token <the-token>
REST_FRAMEWORK = {
    "DEFAULT_AUTHENTICATION_CLASSES": [
        "rest_framework.authentication.TokenAuthentication",
        # Session auth is kept so the browsable API works while developing.
        "rest_framework.authentication.SessionAuthentication",
    ],
    # By default every API endpoint requires a logged-in staff user.
    "DEFAULT_PERMISSION_CLASSES": [
        "rest_framework.permissions.IsAdminUser",
    ],
}
