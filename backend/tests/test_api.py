from fastapi.testclient import TestClient

from app.main import app

client = TestClient(app, headers={"x-api-key": "local-development-key"})


def test_health_endpoints() -> None:
    assert client.get("/health/live").json() == {"status": "alive"}
    assert client.get("/health/ready").status_code == 200


def test_protected_endpoint_requires_key() -> None:
    anonymous = TestClient(app)
    assert anonymous.post("/v1/cases", json={}).status_code == 401


def test_high_risk_action_requires_human_approval() -> None:
    created = client.post(
        "/v1/cases",
        json={
            "customer_id": "c1",
            "subject": "Refund delayed",
            "description": "Please refund the order",
            "priority": "high",
        },
    ).json()
    planned = client.post(f"/v1/cases/{created['case_id']}/run").json()
    assert planned["state"] == "awaiting_approval"
    approved = client.post(
        f"/v1/cases/{created['case_id']}/approval", json={"approved": True, "actor": "supervisor"}
    ).json()
    assert approved["state"] == "resolved"
    assert any("human_decision" in event["action"] for event in approved["audit"])
