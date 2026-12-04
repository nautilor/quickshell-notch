#!/usr/bin/env python3
"""Current weather for the lock screen, from Open-Meteo (no API key). Prints one JSON object.

usage: weather.py <location> <celsius|fahrenheit>
  location: a place name ("Rome"), or empty to guess from the IP address.
"""
import json
import sys
import urllib.parse
import urllib.request


def get(url):
    with urllib.request.urlopen(url, timeout=10) as r:
        return json.load(r)


def main():
    place = sys.argv[1].strip() if len(sys.argv) > 1 else ""
    unit = sys.argv[2] if len(sys.argv) > 2 else "celsius"
    try:
        if place:
            q = urllib.parse.urlencode({"name": place, "count": 1})
            res = get("https://geocoding-api.open-meteo.com/v1/search?" + q).get("results") or []
            if not res:
                print(json.dumps({"error": "location"}))
                return
            lat, lon, city = res[0]["latitude"], res[0]["longitude"], res[0]["name"]
        else:
            ip = get("https://ipwho.is/")
            if not ip.get("success", True):
                print(json.dumps({"error": "location"}))
                return
            lat, lon, city = ip["latitude"], ip["longitude"], ip.get("city", "")
        q = urllib.parse.urlencode({
            "latitude": lat,
            "longitude": lon,
            "current": "temperature_2m,apparent_temperature,weather_code,is_day,wind_speed_10m",
            "daily": "temperature_2m_max,temperature_2m_min",
            "temperature_unit": unit,
            "timezone": "auto",
            "forecast_days": 1,
        })
        w = get("https://api.open-meteo.com/v1/forecast?" + q)
        cur, day = w["current"], w["daily"]
        print(json.dumps({
            "city": city,
            "temp": round(cur["temperature_2m"]),
            "feels": round(cur["apparent_temperature"]),
            "code": cur["weather_code"],
            "isDay": bool(cur["is_day"]),
            "wind": round(cur["wind_speed_10m"]),
            "min": round(day["temperature_2m_min"][0]),
            "max": round(day["temperature_2m_max"][0]),
        }))
    except Exception:
        print(json.dumps({"error": "network"}))


main()
