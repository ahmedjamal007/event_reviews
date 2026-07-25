from django.db import models


class Hall(models.Model):
    """
    A hall inside the قاعة الصداقة complex. Each hall has a maximum seating
    capacity (from the venue's official figures). An event is held in one hall,
    and a hall shouldn't be given more tickets than its capacity.
    """

    name_ar = models.CharField("اسم القاعة", max_length=120, unique=True)
    floor = models.IntegerField("الطابق", default=0)
    capacity = models.PositiveIntegerField("السعة القصوى", default=0)
    is_active = models.BooleanField("مُفعّلة", default=True)

    class Meta:
        ordering = ["-capacity", "name_ar"]

    def __str__(self):
        return self.name_ar


class Event(models.Model):
    """
    Something held at the complex (a wedding, conference, ...). An event has
    many tickets; each ticket can leave one review.
    """

    class EventType(models.TextChoices):
        WEDDING = "wedding", "زواج"
        CONFERENCE = "conference", "مؤتمر"
        GRADUATION = "graduation", "تخرّج"
        SEMINAR = "seminar", "ندوة"
        CONCERT = "concert", "حفل"
        EXHIBITION = "exhibition", "معرض"
        OTHER = "other", "أخرى"

    name = models.CharField("اسم الفعالية", max_length=200)
    event_type = models.CharField(
        "نوع الفعالية",
        max_length=20,
        choices=EventType.choices,
        default=EventType.WEDDING,
    )
    hall = models.ForeignKey(
        Hall,
        on_delete=models.PROTECT,
        related_name="events",
        verbose_name="القاعة",
        null=True,  # nullable at the DB level for easy migration; required in the API
    )
    event_date = models.DateField("تاريخ الفعالية")

    # Admin can close reviews for an event when it's done collecting them.
    reviews_open = models.BooleanField("التقييم مفتوح", default=True)

    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ["-event_date", "name"]

    def __str__(self):
        return f"{self.name} ({self.event_date})"
