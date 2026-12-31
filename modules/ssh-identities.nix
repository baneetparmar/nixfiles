# A single inventory keeps system SOPS declarations and home symlinks in sync.
# The service strings must match the keys in the encrypted YAML exactly.
[
  { service = "github.com"; name = "github_personal"; }
  { service = "google.google.com"; name = "google"; }
  { service = "pesto.dev"; name = "pesto"; }
]
