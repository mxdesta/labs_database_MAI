from pydantic_settings import BaseSettings
from functools import lru_cache
import os


class Settings(BaseSettings):
    """Конфигурация приложения через переменные окружения"""
    
    # Database
    DB_HOST: str = "localhost"
    DB_PORT: int = 5432
    DB_NAME: str = "airline_db"
    DB_USER: str = "postgres"
    DB_PASSWORD: str = "postgres"
    
    # API
    API_TITLE: str = "Airline Management System API"
    API_VERSION: str = "1.0.0"
    API_DESCRIPTION: str = "API для управления рейсами и бронированием авиабилетов"
    
    @property
    def database_url(self) -> str:
        return f"postgresql://{self.DB_USER}:{self.DB_PASSWORD}@{self.DB_HOST}:{self.DB_PORT}/{self.DB_NAME}"
    
    class Config:
        env_file = ".env"
        extra = "ignore"


@lru_cache()
def get_settings() -> Settings:
    return Settings()
