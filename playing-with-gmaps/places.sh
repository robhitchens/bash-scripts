#!/usr/bin/env bash
# security best practices: https://developers.google.com/maps/api-security-best-practices#restricting-api-keys

# Geocoding api: https://developers.google.com/maps/documentation/geocoding/geocoding
function geocodeAddressToCoords {
	local addressInput="$@"
	local urlEncoded="$(echo "$addressInput" | jq -sRr @uri)"
	#local gEncoded="${addressInput// /+}"

	curl -i \
		--location "https://geocode.googleapis.com/v4/geocode/address/${urlEncoded}" \
		-H 'Accept: application/json' \
		-H "X-Goog-Api-Key: $GMAPS_API_KEY" \
		-H 'X-Goog-FieldMask: results.placeId,results.location,results.formattedAddress'

}

function genInput {
	local latitude='37.7937'
	local longitude='-122.3965'
	cat <<EOF
{
  "includedTypes": [
    "bank"
  ],
  "maxResultCount": 10,
  "locationRestriction": {
    "circle": {
      "center": {
        "latitude": $latitude,
        "longitude": $longitude
      },
      "radius": 500.0
    }
  }
}
EOF
}

# Places api: https://developers.google.com/maps/documentation/places/web-service/nearby-search#SearchNearbyRequests
function getPlaces {
	readonly fieldMask='places.displayName,places.formattedAddress'
	curl \
		-i \
		--location "https://places.googleapis.com/v1/places:searchNearby" \
		-H "X-Goog-Api-Key: $GMAPS_API_KEY" \
		-H "X-Goog-FieldMask: $fieldMask" \
		-H 'Content-Type: application/json' \
		-X POST \
		-d "$(genInput)"
}

if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
	getPlaces "$@"
fi
