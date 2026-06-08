package main

import (
	"fmt"
	"os"

	"golang.org/x/crypto/bcrypt"
)

// Run: go run scripts/gen_password_hash.go yourpassword
func main() {
	if len(os.Args) < 2 {
		fmt.Println("Usage: go run scripts/gen_password_hash.go <password>")
		os.Exit(1)
	}

	password := os.Args[1]
	hash, err := bcrypt.GenerateFromPassword([]byte(password), bcrypt.DefaultCost)
	if err != nil {
		fmt.Printf("Error: %v\n", err)
		os.Exit(1)
	}

	fmt.Println(string(hash))
	fmt.Println("\nAdd this to your .env file as APP_PASSWORD_HASH")
}
