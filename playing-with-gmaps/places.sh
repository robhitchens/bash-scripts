#!/usr/bin/env bash
# security best practices: https://developers.google.com/maps/api-security-best-practices#restricting-api-keys

# Geocoding api: https://developers.google.com/maps/documentation/geocoding/geocoding
function geocodeAddressToCoords {
	local addressInput="$@"
	local urlEncoded="$(echo "$addressInput" | jq -sRr @uri)"
	#local gEncoded="${addressInput// /+}"

	local response="$(curl \
		--location "https://geocode.googleapis.com/v4/geocode/address/${urlEncoded}" \
		-H 'Accept: application/json' \
		-H "X-Goog-Api-Key: $GMAPS_API_KEY" \
		-H 'X-Goog-FieldMask: results.placeId,results.location,results.formattedAddress')"

	if [[ "$?" == '0' ]]; then
		echo "$response" | jq '.results[0].location'
	else
		echo "error occurred: $response" >&2
	fi

}

function genInput {
	#local latitude='37.7937'
	#local longitude='-122.3965'
	local latitude="$1"
	local longitude="$2"
	: "lat: $latitude"
	: "lon: $longitude"
	cat <<EOF
{
  "includedTypes": [
    "bank"
  ],
  "maxResultCount": 20,
  "locationRestriction": {
    "circle": {
      "center": {
        "latitude": $latitude,
        "longitude": $longitude
      },
      "radius": 5000.0
    }
  }
}
EOF
}

# Places api: https://developers.google.com/maps/documentation/places/web-service/nearby-search#SearchNearbyRequests
function getPlaces {
	readonly fieldMask='places.displayName,places.formattedAddress'
	while IFS=$'\n' read -r coords; do
		if [[ "$coords" =~ \"latitude\"[:]\ (.+), ]]; then
			latitude="${BASH_REMATCH[1]}"
		elif [[ "$coords" =~ \"longitude\"[:]\ (.+) ]]; then
			longitude="${BASH_REMATCH[1]}"
		fi
	done
	local response="$(curl \
		--location "https://places.googleapis.com/v1/places:searchNearby" \
		-H "X-Goog-Api-Key: $GMAPS_API_KEY" \
		-H "X-Goog-FieldMask: $fieldMask" \
		-H 'Content-Type: application/json' \
		-X POST \
		-d "$(genInput "$latitude" "$longitude")")"
	if [[ "$?" == 0 ]]; then
		echo "$response" | jq '.places | map(select(.displayName.text | test(".*WSFS.*")))'
	else
		echo "error occurred: $response" >&2
	fi
}

function genInputTextQuery {
	local latitude="$1"
	local longitude="$2"
	: "lat: $latitude"
	: "lon: $longitude"
	cat <<EOF
{
  "textQuery": "WSFS",
  "includedType": "bank",
  "maxResultCount": 20,
  "locationBias": {
    "circle": {
      "center": {
        "latitude": $latitude,
        "longitude": $longitude
      },
      "radius": 5000.0
    }
  }
}
EOF
}

# https://developers.google.com/maps/documentation/places/web-service/text-search
function getPlacesText {
	readonly fieldMask='places.displayName,places.formattedAddress,places.location'
	while IFS=$'\n' read -r coords; do
		if [[ "$coords" =~ \"latitude\"[:]\ (.+), ]]; then
			latitude="${BASH_REMATCH[1]}"
		elif [[ "$coords" =~ \"longitude\"[:]\ (.+) ]]; then
			longitude="${BASH_REMATCH[1]}"
		fi
	done
	local response="$(curl \
		--location "https://places.googleapis.com/v1/places:searchText" \
		-H "X-Goog-Api-Key: $GMAPS_API_KEY" \
		-H "X-Goog-FieldMask: $fieldMask" \
		-H 'Content-Type: application/json' \
		-X POST \
		-d "$(genInputTextQuery "$latitude" "$longitude")")"
	if [[ "$?" == 0 ]]; then
		echo "$response"
	else
		echo "error occurred: $response" >&2
	fi
}

if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
	getPlaces "$@"
fi
