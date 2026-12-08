package fakedynu

import (
	"fmt"
	"net/http"
	"strings"
	"testing"
)

func TestFakeServerRejectsContent(t *testing.T) {
	recordTypes := []string{"TXT", "SPF"}
	for _, recordType := range recordTypes {
		checkRejectsContentForRecordType(t, recordType)
	}
}

func checkRejectsContentForRecordType(t *testing.T, recordType string) {
	server := NewServer()
	defer server.Close()

	body := fmt.Sprintf(`{"nodeName": "txt", "recordType":"%s", "content":"hello", "ttl":90}`, recordType)
	req, _ := http.NewRequest(http.MethodPost, server.BaseURL()+"/dns/1001/record", strings.NewReader(body))
	req.Header.Set("Content-Type", "application/json")
	req.Header.Set("API-KEY", "test-key")

	resp, err := server.Client().Do(req)
	if err != nil {
		t.Fatal(err)
	}
	defer resp.Body.Close()

	if resp.StatusCode != 505 {
		t.Fatalf("expected 505, got %d", resp.StatusCode)
	}
}
