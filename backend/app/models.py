from typing import Literal

from pydantic import BaseModel, Field


class CaseInput(BaseModel):
    customer_id: str = Field(min_length=1, max_length=100)
    subject: str = Field(min_length=2, max_length=300)
    description: str = Field(min_length=2, max_length=10_000)
    priority: Literal["low", "normal", "high", "critical"] = "normal"


class ApprovalInput(BaseModel):
    approved: bool
    actor: str = Field(min_length=1, max_length=100)
