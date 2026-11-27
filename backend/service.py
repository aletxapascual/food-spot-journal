"""Business rules: validate the request, call the repository and convert entities to DTOs."""
from typing import List
from fastapi import HTTPException, status
from sqlalchemy.orm import Session
from models import FoodSpotModel, VisitModel
from repository import CategoryRepository, FoodSpotRepository
from schemas import (CategoryResponseDTO, FoodSpotCreateDTO, FoodSpotResponseDTO,
                     VisitCreateDTO, VisitResponseDTO)


class FoodSpotService:
    """Logic for categories, spots and visits."""

    def __init__(self, db: Session):
        self.categories = CategoryRepository(db)
        self.spots = FoodSpotRepository(db)

    def list_categories(self) -> List[CategoryResponseDTO]:
        """Returns every category as DTOs."""
        return [CategoryResponseDTO.model_validate(c) for c in self.categories.get_all()]

    def list_spots(self, skip: int = 0, limit: int = 20) -> List[FoodSpotResponseDTO]:
        """Returns one page of shared spots as DTOs."""
        return [FoodSpotResponseDTO.from_orm_model(s) for s in self.spots.get_all_paginated(skip, limit)]

    def get_spot(self, spot_id: int) -> FoodSpotResponseDTO:
        """Returns one spot, or 404 if it does not exist."""
        spot = self.spots.get_by_id(spot_id)
        if spot is None:
            raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Spot not found")
        return FoodSpotResponseDTO.from_orm_model(spot)

    def create_spot(self, dto: FoodSpotCreateDTO) -> FoodSpotResponseDTO:
        """Saves a spot with its first visit.
        Business rule: the category is matched by name; if no user created it before, it is created now."""
        category_name = dto.category_name.strip()
        category = self.categories.get_by_name(category_name) or self.categories.create(category_name)
        spot = FoodSpotModel(
            name=dto.name.strip(),
            review=dto.review.strip(),
            latitude=dto.latitude,
            longitude=dto.longitude,
            category_id=category.id,
            created_at=dto.created_at,
        )
        visit = VisitModel(
            visit_date=dto.first_visit.visit_date,
            price=dto.first_visit.price,
            would_return=dto.first_visit.would_return,
        )
        saved = self.spots.create_with_visit(spot, visit)
        return FoodSpotResponseDTO.from_orm_model(self.spots.get_by_id(saved.id))

    def add_visit(self, spot_id: int, dto: VisitCreateDTO) -> VisitResponseDTO:
        """Saves a new visit. Business rule: the spot must exist (404 if not)."""
        if self.spots.get_by_id(spot_id) is None:
            raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Spot not found")
        visit = VisitModel(
            spot_id=spot_id,
            visit_date=dto.visit_date,
            price=dto.price,
            would_return=dto.would_return,
        )
        return VisitResponseDTO.model_validate(self.spots.add_visit(visit))
