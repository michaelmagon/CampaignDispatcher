# Gracefully serve the last page when ?page= is past the end instead of raising.
require "pagy/extras/overflow"

Pagy::DEFAULT[:limit] = 20
Pagy::DEFAULT[:overflow] = :last_page
