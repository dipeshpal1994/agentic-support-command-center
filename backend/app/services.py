from __future__ import annotations

from dataclasses import asdict, dataclass, field
from datetime import UTC, datetime
from uuid import uuid4


@dataclass
class SupportCase:
    case_id: str
    customer_id: str
    subject: str
    description: str
    priority: str
    state: str = "new"
    proposed_action: str | None = None
    audit: list[dict[str, str]] = field(default_factory=list)


class AgentService:
    def __init__(self) -> None:
        self._cases: dict[str, SupportCase] = {}

    def _event(self, action: str) -> dict[str, str]:
        return {"action": action, "at": datetime.now(UTC).isoformat()}

    def create(self, customer_id: str, subject: str, description: str, priority: str) -> dict[str, object]:
        case = SupportCase(str(uuid4()), customer_id, subject, description, priority)
        case.audit.append(self._event("case_created"))
        self._cases[case.case_id] = case
        return asdict(case)

    def run(self, case_id: str) -> dict[str, object]:
        case = self._cases[case_id]
        text = f"{case.subject} {case.description}".casefold()
        if "refund" in text:
            case.proposed_action = "issue_refund_after_order_and_policy_verification"
            case.state = "awaiting_approval"
        else:
            case.proposed_action = "send_knowledge_base_response"
            case.state = "resolved"
        case.audit.append(self._event(f"agent_planned:{case.proposed_action}"))
        return asdict(case)

    def approve(self, case_id: str, approved: bool, actor: str) -> dict[str, object]:
        case = self._cases[case_id]
        if case.state != "awaiting_approval":
            raise ValueError("case is not awaiting approval")
        case.state = "resolved" if approved else "rejected"
        case.audit.append(self._event(f"human_decision:{actor}:{approved}"))
        return asdict(case)
