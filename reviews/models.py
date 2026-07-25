from django.db import models


class Question(models.Model):
    """
    One question shown on the review form. Questions are shared by all events
    and are ordered by `order`. Admin can add/edit them in the Django admin.
    """

    class QuestionType(models.TextChoices):
        STARS = "stars", "تقييم بالنجوم (1-5)"
        YES_NO = "yes_no", "نعم / لا"
        TEXT = "text", "نص حر"

    text_ar = models.CharField("نص السؤال", max_length=255)
    question_type = models.CharField(
        "النوع", max_length=10, choices=QuestionType.choices, default=QuestionType.STARS
    )
    is_required = models.BooleanField("إجباري", default=True)
    order = models.PositiveIntegerField("الترتيب", default=0)
    is_active = models.BooleanField("مُفعّل", default=True)

    class Meta:
        ordering = ["order", "id"]

    def __str__(self):
        return self.text_ar


class Review(models.Model):
    """
    One review, tied to exactly one ticket (OneToOne). Anonymous — no login.
    """

    ticket = models.OneToOneField(
        "tickets.Ticket", on_delete=models.CASCADE, related_name="review"
    )
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ["-created_at"]

    def __str__(self):
        return f"مراجعة التذكرة {self.ticket.ticket_number}"


class Answer(models.Model):
    """
    One answer inside a review. Only the field matching the question type is
    used: stars -> value_int, yes_no -> value_bool, text -> value_text.
    """

    review = models.ForeignKey(Review, on_delete=models.CASCADE, related_name="answers")
    question = models.ForeignKey(Question, on_delete=models.PROTECT, related_name="answers")
    value_int = models.PositiveSmallIntegerField(null=True, blank=True)
    value_bool = models.BooleanField(null=True, blank=True)
    value_text = models.TextField(blank=True)

    class Meta:
        constraints = [
            models.UniqueConstraint(
                fields=["review", "question"], name="uniq_answer_per_question"
            )
        ]

    def __str__(self):
        return f"إجابة السؤال {self.question_id}"
