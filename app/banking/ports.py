"""Read-only bank integration ports; no provider network code is active."""
from __future__ import annotations

from dataclasses import dataclass
from datetime import date
from decimal import Decimal
from enum import StrEnum
from typing import Protocol


class BankProvider(StrEnum):
    CAIXABANK = "caixabank"
    REVOLUT = "revolut"


@dataclass(frozen=True, slots=True)
class BankAccount:
    provider: BankProvider
    provider_account_id: str
    display_name: str
    currency: str
    balance: Decimal


@dataclass(frozen=True, slots=True)
class BankTransaction:
    provider: BankProvider
    provider_transaction_id: str
    account_id: str
    booking_date: date
    amount: Decimal
    currency: str
    description: str


class ReadOnlyBankProvider(Protocol):
    """The port deliberately has query operations only."""

    def list_accounts(self) -> list[BankAccount]:
        ...

    def list_transactions(
        self, account_id: str, *, start_date: date, end_date: date
    ) -> list[BankTransaction]:
        ...


class EnableBankingReadOnlyAdapter:
    """Unconfigured placeholder for a future server-side adapter."""

    def __init__(self, provider: BankProvider) -> None:
        self.provider = provider

    def list_accounts(self) -> list[BankAccount]:
        raise NotImplementedError("Enable Banking is not configured")

    def list_transactions(
        self, account_id: str, *, start_date: date, end_date: date
    ) -> list[BankTransaction]:
        raise NotImplementedError("Enable Banking is not configured")
