from django.db import models


class Ticket(models.Model):
    """
    A ticket handed to a guest. It belongs to one event, and it can have one
    review (filled in later by the guest on the review page).

    The ticket_number is what the guest types on the website to find their
    review form, so it is unique and indexed.
    """

    event = models.ForeignKey(
        "events.Event", on_delete=models.CASCADE, related_name="tickets"
    )
    ticket_number = models.CharField("رقم التذكرة", max_length=32, unique=True, db_index=True)
    holder_name = models.CharField("اسم الضيف", max_length=200, blank=True)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ["ticket_number"]

    def __str__(self):
        return self.ticket_number

    @property
    def is_reviewed(self) -> bool:
        """True if this ticket already has a review (OneToOne reverse)."""
        return hasattr(self, "review")
