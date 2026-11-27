"""HTTP routes of the API."""
from typing import List
from fastapi import APIRouter, Depends, Query, status
from sqlalchemy.orm import Session
from database import get_db
from schemas import (CategoryResponseDTO, FoodSpotCreateDTO, FoodSpotResponseDTO,
                     VisitCreateDTO, VisitResponseDTO)
from service import FoodSpotService

router = APIRouter(prefix="/api/v1", tags=["Food spots"])


@router.get("/categories", response_model=List[CategoryResponseDTO], status_code=status.HTTP_200_OK)
def list_categories(db: Session = Depends(get_db)):
    """Returns every category."""
    return FoodSpotService(db).list_categories()


@router.get("/spots", response_model=List[FoodSpotResponseDTO], status_code=status.HTTP_200_OK)
def list_spots(
    skip: int = Query(0, ge=0, description="Records to skip"),
    limit: int = Query(20, ge=1, le=100, description="Page size"),
    db: Session = Depends(get_db),
):
    """Returns the shared spots, newest first, with category and visits."""
    return FoodSpotService(db).list_spots(skip=skip, limit=limit)


@router.get("/spots/{spot_id}", response_model=FoodSpotResponseDTO, status_code=status.HTTP_200_OK)
def get_spot(spot_id: int, db: Session = Depends(get_db)):
    """Returns one spot or 404."""
    return FoodSpotService(db).get_spot(spot_id)


@router.post("/spots", response_model=FoodSpotResponseDTO, status_code=status.HTTP_201_CREATED)
def create_spot(dto: FoodSpotCreateDTO, db: Session = Depends(get_db)):
    """Registers a spot with its first visit."""
    return FoodSpotService(db).create_spot(dto)


@router.post("/spots/{spot_id}/visits", response_model=VisitResponseDTO, status_code=status.HTTP_201_CREATED)
def add_visit(spot_id: int, dto: VisitCreateDTO, db: Session = Depends(get_db)):
    """Registers a new visit for an existing spot."""
    return FoodSpotService(db).add_visit(spot_id, dto)
