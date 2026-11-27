"""Entry point of the Food Spot Journal web service."""
import logging
import uvicorn
from fastapi import FastAPI, Request, status
from fastapi.responses import JSONResponse
from sqlalchemy.exc import SQLAlchemyError
from router import router as food_spot_router

# Tables are created with database/schema.sql, not automatically at startup.
app = FastAPI(
    title="Food Spot Journal API",
    description="RESTful API with FastAPI, Pydantic v2, SQLAlchemy and PostgreSQL",
    version="1.0.0",
)

app.include_router(food_spot_router)


@app.exception_handler(SQLAlchemyError)
def database_error_handler(request: Request, exc: SQLAlchemyError):
    """Any database failure becomes a clear 503 JSON answer instead of a generic 500."""
    logging.getLogger("uvicorn.error").error("Database error on %s: %s", request.url.path, exc)
    return JSONResponse(
        status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
        content={"detail": "The database is not available. Try again later."},
    )


if __name__ == "__main__":
    # The Android emulator reaches this PC's 127.0.0.1 through http://10.0.2.2:8000
    uvicorn.run("main:app", host="127.0.0.1", port=8000, reload=True)
