"""Database queries. joinedload brings each spot with its category and visits in one query (no N+1)."""
from typing import List, Optional
from sqlalchemy.orm import Session, joinedload
from models import CategoryModel, FoodSpotModel, VisitModel


class CategoryRepository:
    """Reads categories."""

    def __init__(self, db: Session):
        self.db = db

    def get_all(self) -> List[CategoryModel]:
        return self.db.query(CategoryModel).order_by(CategoryModel.id).all()

    def exists(self, category_id: int) -> bool:
        return self.db.query(CategoryModel.id).filter(CategoryModel.id == category_id).first() is not None


class FoodSpotRepository:
    """Reads and writes spots and their visits."""

    def __init__(self, db: Session):
        self.db = db

    def get_all_paginated(self, skip: int = 0, limit: int = 20) -> List[FoodSpotModel]:
        return (
            self.db.query(FoodSpotModel)
            .options(joinedload(FoodSpotModel.category), joinedload(FoodSpotModel.visits))
            .order_by(FoodSpotModel.id.desc())
            .offset(skip)
            .limit(limit)
            .all()
        )

    def get_by_id(self, spot_id: int) -> Optional[FoodSpotModel]:
        return (
            self.db.query(FoodSpotModel)
            .options(joinedload(FoodSpotModel.category), joinedload(FoodSpotModel.visits))
            .filter(FoodSpotModel.id == spot_id)
            .first()
        )

    def create_with_visit(self, spot: FoodSpotModel, visit: VisitModel) -> FoodSpotModel:
        """Saves the spot and its first visit in one transaction."""
        spot.visits.append(visit)
        self.db.add(spot)
        self.db.commit()
        self.db.refresh(spot)
        return spot

    def add_visit(self, visit: VisitModel) -> VisitModel:
        self.db.add(visit)
        self.db.commit()
        self.db.refresh(visit)
        return visit
