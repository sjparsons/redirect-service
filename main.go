package main

import (
	"net/http"
	"os"
)

func main() {
	target := os.Getenv("REDIRECT_URL")
	if target == "" {
		target = "https://example.com"
	}

	http.ListenAndServe(":8080", http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		http.Redirect(w, r, target, http.StatusMovedPermanently)
	}))
}
