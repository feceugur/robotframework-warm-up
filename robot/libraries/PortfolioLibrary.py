"""Our own keywords, written in Python."""
from decimal import Decimal


class PortfolioLibrary:
    ROBOT_LIBRARY_SCOPE = "GLOBAL"

    def calculate_remaining_cash(self, cash: str, *amounts: str) -> str:
        """Robot name: Calculate Remaining Cash

        Decimal is used because float is not exact for money.
        """
        spent = sum((Decimal(amount) for amount in amounts), Decimal("0"))
        return str(Decimal(cash) - spent)
