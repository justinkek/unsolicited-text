{
  name,
  interface: { displayName: (.displayName // .name), shortDescription: .description },
  plugins: [{ name, source: { source: "local", path: "./distributions/codex" } }]
}
