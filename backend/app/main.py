from __future__ import annotations

import logging
from time import perf_counter
from uuid import uuid4

from fastapi import FastAPI, HTTPException, Request
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse

from .config import get_settings
from .models import ApprovalInput, CaseInput
from .services import AgentService

service = AgentService()


settings = get_settings()
logging.basicConfig(level=settings.log_level, format="%(asctime)s %(levelname)s %(message)s")
logger = logging.getLogger(__name__)
app = FastAPI(title=settings.app_name, version="0.1.0")
app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.origins,
    allow_credentials=False,
    allow_methods=["GET", "POST"],
    allow_headers=["content-type", "x-api-key", "x-request-id"],
)


@app.middleware("http")
async def request_boundary(request: Request, call_next):
    request_id = request.headers.get("x-request-id") or str(uuid4())
    started = perf_counter()
    if request.url.path.startswith("/v1/") and request.headers.get("x-api-key") != settings.api_key:
        return JSONResponse(status_code=401, content={"detail": "unauthorized", "request_id": request_id})
    response = await call_next(request)
    response.headers["x-request-id"] = request_id
    response.headers["x-content-type-options"] = "nosniff"
    response.headers["cache-control"] = "no-store"
    logger.info(
        "request method=%s path=%s status=%s duration_ms=%.2f request_id=%s",
        request.method,
        request.url.path,
        response.status_code,
        (perf_counter() - started) * 1000,
        request_id,
    )
    return response


@app.get("/health/live")
async def live() -> dict[str, str]:
    return {"status": "alive"}


@app.get("/health/ready")
async def ready() -> dict[str, str]:
    return {"status": "ready", "environment": settings.environment}


@app.post("/v1/cases", status_code=201)
async def create_case(payload: CaseInput) -> dict[str, object]:
    return service.create(payload.customer_id, payload.subject, payload.description, payload.priority)


@app.post("/v1/cases/{case_id}/run")
async def run_agent(case_id: str) -> dict[str, object]:
    try:
        return service.run(case_id)
    except KeyError as error:
        raise HTTPException(status_code=404, detail="case not found") from error


@app.post("/v1/cases/{case_id}/approval")
async def approve(case_id: str, payload: ApprovalInput) -> dict[str, object]:
    try:
        return service.approve(case_id, payload.approved, payload.actor)
    except KeyError as error:
        raise HTTPException(status_code=404, detail="case not found") from error
    except ValueError as error:
        raise HTTPException(status_code=409, detail=str(error)) from error
