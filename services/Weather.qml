pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.config

// Current weather for the lock screen (scripts/weather.py, Open-Meteo). Only fetched while a lock screen widget uses it.
Singleton {
	id: root

	property bool ready: false
	property bool loading: false
	property string error: ""
	property string city: ""
	property int temp: 0
	property int feels: 0
	property int min: 0
	property int max: 0
	property int wind: 0
	property int code: 0
	property bool isDay: true

	readonly property bool wanted: LockLayout.enabled("weather")
	readonly property string unitSymbol: Settings.weatherFahrenheit ? "°F" : "°C"
	readonly property string windUnit: Settings.weatherFahrenheit ? "mph" : "km/h"
	readonly property string script: Quickshell.shellPath("scripts/weather.py")

	// WMO weather codes
	readonly property string condition: {
		const c = code;
		if (c === 0)
			return isDay ? "Sunny" : "Clear";
		if (c <= 2)
			return "Partly cloudy";
		if (c === 3)
			return "Overcast";
		if (c === 45 || c === 48)
			return "Fog";
		if (c >= 51 && c <= 57)
			return "Drizzle";
		if (c >= 61 && c <= 67)
			return "Rain";
		if (c >= 71 && c <= 77)
			return "Snow";
		if (c >= 80 && c <= 82)
			return "Showers";
		if (c === 85 || c === 86)
			return "Snow showers";
		if (c >= 95)
			return "Thunderstorm";
		return "Unknown";
	}
	readonly property string icon: {
		const c = code;
		if (c === 0)
			return isDay ? "sunny" : "bedtime";
		if (c <= 2)
			return isDay ? "partly_cloudy_day" : "partly_cloudy_night";
		if (c === 3)
			return "cloud";
		if (c === 45 || c === 48)
			return "foggy";
		if ((c >= 51 && c <= 67) || (c >= 80 && c <= 82))
			return "rainy";
		if ((c >= 71 && c <= 77) || c === 85 || c === 86)
			return "weather_snowy";
		if (c >= 95)
			return "thunderstorm";
		return "cloud";
	}

	function refresh() {
		if (!wanted || proc.running)
			return;
		loading = true;
		proc.command = ["python3", script, Settings.weatherLocation, Settings.weatherFahrenheit ? "fahrenheit" : "celsius"];
		proc.running = true;
	}

	onWantedChanged: if (wanted)
		refresh()
	Connections {
		target: Settings
		function onWeatherLocationChanged() {
			debounce.restart();
		}
		function onWeatherFahrenheitChanged() {
			debounce.restart();
		}
	}
	Timer {
		id: debounce
		interval: 800
		onTriggered: {
			proc.running = false;
			root.refresh();
		}
	}
	Timer {
		interval: 1800000
		running: root.wanted
		repeat: true
		triggeredOnStart: true
		onTriggered: root.refresh()
	}

	Process {
		id: proc
		stdout: StdioCollector {
			onStreamFinished: {
				root.loading = false;
				try {
					const r = JSON.parse(text);
					if (r.error) {
						root.error = r.error === "location" ? "Location not found" : "Offline";
						return;
					}
					root.error = "";
					root.city = r.city;
					root.temp = r.temp;
					root.feels = r.feels;
					root.min = r.min;
					root.max = r.max;
					root.wind = r.wind;
					root.code = r.code;
					root.isDay = r.isDay;
					root.ready = true;
				} catch (e) {
					root.error = "Offline";
				}
			}
		}
	}
}
