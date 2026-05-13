"""
Predefined city-country pairs for Erasmus destinations.

Used by Pydantic validation so city always belongs to the selected country.
"""

from typing import Dict, List

# Keys must match dropdown labels sent by the Flutter client.
COUNTRY_CITIES: Dict[str, List[str]] = {
    "Poland": ["Krakow", "Warsaw", "Lublin", "Katowice", "Wroclaw"],
    "Germany": ["Berlin", "Munich", "Cologne", "Aachen"],
    "Italy": ["Rome", "Milan", "Florence", "Venice"],
    "France": ["Paris", "Lyon", "Nice"],
    "Spain": ["Madrid", "Barcelona", "Valencia"],
    "Czech Republic": ["Prague", "Brno"],
    "Austria": ["Vienna", "Graz"],
    "Hungary": ["Budapest", "Debrecen"],
}


def list_countries() -> List[str]:
    return sorted(COUNTRY_CITIES.keys())


def cities_for_country(country: str) -> List[str]:
    return list(COUNTRY_CITIES.get(country, []))


def is_valid_pair(country: str, city: str) -> bool:
    cities = COUNTRY_CITIES.get(country)
    if not cities:
        return False
    return city in cities
