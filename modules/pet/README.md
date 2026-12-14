# pet

Reusable module published in the Terrakube private registry (organization `lab`, name `pet`,
provider `random`). It generates a prefixed random name.

```hcl
module "pet" {
  source  = "terrakube-reg.localhost/lab/pet/random"
  version = "1.0.0"
  prefix  = "demo"
}
```

Inputs: `prefix` (default `lab`), `length` (default `2`). Output: `name`.

Releases: push a tag `pet-vX.Y.Z`; the registry strips the `pet-` tag prefix and the `v` and imports
`X.Y.Z`.
