// Rollout Lab example app for Go. See ../SPEC.md for what every example does.
//
//	go run .                                  offline, with the demo flags in ../shared/flags.json
//	ROLLOUTLAB_SERVER_KEY=rl_srv_… go run .   live, against your own project
package main

import (
	"context"
	"encoding/json"
	"fmt"
	"io"
	"log"
	"net/http"
	"os"
	"path/filepath"
	"strings"

	rolloutlab "rolloutlab.dev/go"
)

var flagKeys = []string{"banner.holiday", "maintenance.mode", "search.new-ranking", "checkout.layout", "beta.dashboard"}

func shared(file string) []byte {
	b, err := os.ReadFile(filepath.Join("..", "shared", file))
	if err != nil {
		log.Fatal(err)
	}
	return b
}

// offlineAPI serves the demo ruleset in place of the API, so the example runs without an account.
// Your app never needs this: pass your server key and the SDK fetches your flags.
type offlineAPI struct{}

func (offlineAPI) RoundTrip(r *http.Request) (*http.Response, error) {
	res := &http.Response{StatusCode: http.StatusAccepted, Header: http.Header{}, Body: http.NoBody, Request: r}
	if strings.HasSuffix(r.URL.Path, "/sdk/v1/flags") {
		res.StatusCode = http.StatusOK
		res.Header.Set("content-type", "application/json")
		res.Body = io.NopCloser(strings.NewReader(string(shared("flags.json"))))
	}
	return res, nil
}

func main() {
	var users []rolloutlab.EvalContext
	if err := json.Unmarshal(shared("users.json"), &users); err != nil {
		log.Fatal(err)
	}
	serverKey := os.Getenv("ROLLOUTLAB_SERVER_KEY")
	live := serverKey != ""

	opts := rolloutlab.Options{
		SDKKey:  serverKey,
		BaseURL: os.Getenv("ROLLOUTLAB_URL"), // empty means https://api.rolloutlab.dev
		OnError: func(err error) { fmt.Fprintln(os.Stderr, err) },
	}
	if !live {
		opts.SDKKey = "rl_srv_offline_demo"
		opts.HTTPClient = &http.Client{Transport: offlineAPI{}}
		opts.PollInterval = -1 // no polling
	}
	ctx := context.Background()
	flags, err := rolloutlab.New(ctx, opts)
	if err != nil {
		log.Fatal(err)
	}
	_ = flags.Ready(ctx) // errors already went to OnError; flags serve fallbacks

	mode := "offline demo flags"
	if live {
		mode = "live"
	}
	fmt.Printf("Rollout Lab example app (%s)\n", mode)
	for _, user := range users {
		fmt.Println()
		fmt.Printf("%v  plan=%v  country=%v  appVersion=%v  email=%v\n",
			user["key"], user["plan"], user["country"], user["appVersion"], user["email"])
		for _, key := range flagKeys {
			// Boolean flags read with IsEnabled; Detail also tells you why.
			var fallback any = false
			if key == "checkout.layout" {
				fallback = "classic"
			}
			d := flags.Detail(key, fallback, user)
			// The reason prints as "RULE_MATCH paid-plans", "FALLTHROUGH rollout", "TARGET_MATCH"…
			fmt.Printf("  %-20s%-10v%s\n", key, d.Value, d.Reason)
		}
	}

	// What the app does with those values, for one user.
	var ben rolloutlab.EvalContext
	for _, u := range users {
		if u["key"] == "user-ben" {
			ben = u
		}
	}
	fmt.Println()
	fmt.Printf("As %v:\n", ben["key"])
	if flags.IsEnabled("maintenance.mode", ben) {
		fmt.Println("  Down for maintenance")
	}
	if flags.IsEnabled("banner.holiday", ben) {
		fmt.Println("  Show the holiday banner")
	}
	fmt.Println("  Search ranking:", pick(flags.IsEnabled("search.new-ranking", ben), "new", "current"))
	fmt.Println("  Checkout:", flags.String("checkout.layout", "classic", ben))
	fmt.Println("  Dashboard:", pick(flags.IsEnabled("beta.dashboard", ben), "beta", "current"))

	// A conversion event, used by experiments to compare variations.
	flags.TrackValue("checkout.completed", 49, ben)
	fmt.Println("  Tracked checkout.completed (49)")

	if err := flags.Close(); err != nil { // sends queued events and stops polling
		fmt.Fprintln(os.Stderr, err)
	}
}

func pick(on bool, yes, no string) string {
	if on {
		return yes
	}
	return no
}
