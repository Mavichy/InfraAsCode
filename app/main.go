package main

import (
	"html/template"
	"log"
	"net/http"
	"os"
)

func main() {
	hostname, err := os.Hostname()
	if err != nil {
		log.Fatal(err)
	}

	page := template.Must(template.ParseFiles("index.html"))

	http.HandleFunc("/{$}", func(w http.ResponseWriter, r *http.Request) {
		if err := page.Execute(w, hostname); err != nil {
			log.Println(err)
		}
	})

	http.HandleFunc("/style.css", func(w http.ResponseWriter, r *http.Request) {
		http.ServeFile(w, r, "style.css")
	})

	http.HandleFunc("/background.png", func(w http.ResponseWriter, r *http.Request) {
		http.ServeFile(w, r, "background.png")
	})

	log.Println("Server started on port 8080")
	log.Fatal(http.ListenAndServe(":8080", nil))
}
