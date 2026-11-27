"""Database queries. joinedload brings each spot with its category and visits in one query (no N+1)."""
from typing import List, Optional
from sqlalchemy import func
from sqlalchemy.orm import Session, joinedload
from models import CategoryModel, FoodSpotModel, VisitModel


class CategoryRepository:
    """Reads and creates categories."""

    def __init__(self, db: Session):
        self.db = db

    def get_all(self) -> List[CategoryModel]:
        """Returns every category ordered by id."""
        return self.db.query(CategoryModel).order_by(CategoryModel.id).all()

    def get_by_name(self, name: str) -> Optional[CategoryModel]:
        """Finds a category by name, ignoring upper and lower case."""
        return self.db.query(CategoryModel).filter(func.lower(CategoryModel.name) == name.lower()).first()

    def create(self, name: str) -> CategoryModel:
        """Adds a new category to the session (saved with the spot's commit)."""
        category = CategoryModel(name=name)
        self.db.add(category)
        self.db.flush()
        return category


class FoodSpotRepository:
    """Reads and writes spots and their visits."""

    def __init__(self, db: Session):
        self.db = db

    def get_all_paginated(self, skip: int = 0, limit: int = 20) -> List[FoodSpotModel]:
        """Returns one page of spots, newest first, with category and visits."""
        return (
            self.db.query(FoodSpotModel)
            .options(joinedload(FoodSpotModel.category), joinedload(FoodSpotModel.visits))
            .order_by(FoodSpotModel.id.desc())
            .offset(skip)
            .limit(limit)
            .all()
        )

    def get_by_id(self, spot_id: int) -> Optional[FoodSpotModel]:
        """Returns one spot with category and visits, or None."""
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
        """Saves one more visit of an existing spot."""
        self.db.add(visit)
        self.db.commit()
        self.db.refresh(visit)
        return visit
