"""ORM entities that map the three PostgreSQL tables."""
from sqlalchemy import Boolean, Column, Date, DateTime, Float, ForeignKey, Integer, Numeric, String, Text
from sqlalchemy.orm import relationship
from database import Base


class CategoryModel(Base):
    """Type of food (tacos, seafood...). One category has many spots."""
    __tablename__ = "categories"
    id = Column(Integer, primary_key=True, index=True)
    name = Column(String(50), nullable=False, unique=True)
    spots = relationship("FoodSpotModel", back_populates="category")


class FoodSpotModel(Base):
    """A food spot shared by a user. Belongs to a category and has many visits."""
    __tablename__ = "food_spots"
    id = Column(Integer, primary_key=True, index=True)
    name = Column(String(100), nullable=False)
    review = Column(Text, nullable=False)
    latitude = Column(Float, nullable=True)
    longitude = Column(Float, nullable=True)
    category_id = Column(Integer, ForeignKey("categories.id"), nullable=False)
    created_at = Column(DateTime, nullable=False)
    category = relationship("CategoryModel", back_populates="spots")
    visits = relationship("VisitModel", back_populates="spot", order_by="VisitModel.visit_date.desc()")


class VisitModel(Base):
    """One visit to a spot: date, price paid and whether the user would return."""
    __tablename__ = "visits"
    id = Column(Integer, primary_key=True, index=True)
    spot_id = Column(Integer, ForeignKey("food_spots.id", ondelete="CASCADE"), nullable=False)
    visit_date = Column(Date, nullable=False)
    price = Column(Numeric(10, 2), nullable=False)
    would_return = Column(Boolean, nullable=False)
    spot = relationship("FoodSpotModel", back_populates="visits")
