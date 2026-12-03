def owned: if .author then .author
  elif .repository then { name: (.repository | split("/")[0]) }
  else { name: .name } end;

{
  name,
  description,
  owner: owned,
  plugins: [{ name, source: "./distributions/claude", description }]
}
