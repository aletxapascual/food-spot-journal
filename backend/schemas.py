"""Pydantic v2 DTOs: the JSON the API accepts and returns."""
from datetime import date, datetime
from typing import Any, List, Optional
from pydantic import BaseModel, ConfigDict, Field


class CategoryResponseDTO(BaseModel):
    """Category as returned by the API."""
    id: int
    name: str

    model_config = ConfigDict(from_attributes=True)


class VisitCreateDTO(BaseModel):
    """Data needed to register a visit."""
    visit_date: date
    price: float = Field(..., ge=0, description="Price paid, zero or more")
    would_return: bool


class VisitResponseDTO(VisitCreateDTO):
    """Visit as returned by the API."""
    id: int

    model_config = ConfigDict(from_attributes=True)


class FoodSpotCreateDTO(BaseModel):
    """Data needed to share a spot. Every spot is created with its first visit."""
    name: str = Field(..., min_length=2, max_length=100)
    review: str = Field(..., min_length=1)
    latitude: Optional[float] = Field(None, ge=-90, le=90)
    longitude: Optional[float] = Field(None, ge=-180, le=180)
    category_name: str = Field(..., min_length=2, max_length=50, description="Reused if it exists, created if not")
    created_at: datetime
    first_visit: VisitCreateDTO


class FoodSpotResponseDTO(BaseModel):
    """Spot as returned by the API, with its category name and visits."""
    id: int
    name: str
    review: str
    latitude: Optional[float]
    longitude: Optional[float]
    category_name: str
    created_at: datetime
    visits: List[VisitResponseDTO]

    @classmethod
    def from_orm_model(cls, spot: Any) -> "FoodSpotResponseDTO":
        """Explicit conversion from the ORM entity to the DTO."""
        return cls(
            id=spot.id,
            name=spot.name,
            review=spot.review,
            latitude=spot.latitude,
            longitude=spot.longitude,
            category_name=spot.category.name if spot.category else "No category",
            created_at=spot.created_at,
            visits=[VisitResponseDTO.model_validate(v) for v in spot.visits],
        )
