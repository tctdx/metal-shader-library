# Metal Shader Library

A work in progress for people building video effects with an AI coding assistant. The repository contains Metal Shading Language source you can read, adapt and integrate into your own host. It ships without an app, model or rendering service.

**[Connect an AI client](#connect-an-ai-client)** · **[Browse 50 animations and 51 effects](CATALOG.md)** · [Standalone example](examples/silver_print.metal) · [Agent instructions](AGENTS.md)

## Connect an AI client

The optional [Rust MCP server](mcp/src/main.rs) speaks JSON-RPC on stdio. Its catalog is compiled into the binary. It returns source as text and has no file, network or GPU tools. Your AI client can still send that text to its model provider.

From the repo root, with Rust 1.85+ and Cargo installed, run

```sh
cargo build --release --locked --manifest-path mcp/Cargo.toml
cargo test --locked --manifest-path mcp/Cargo.toml
```

For Codex, register the resulting binary from the same directory.

```sh
codex mcp add metal-shaders -- "$PWD/mcp/target/release/metal-shader-mcp"
```

For other stdio clients, replace the path below with the absolute path to the executable and restart your client.

```json
{
  "mcpServers": {
    "metal-shaders": {
      "command": "/absolute/path/to/metal-shader-library/mcp/target/release/metal-shader-mcp"
    }
  }
}
```

Try asking your agent

> Use list_effects to find wipes, read_effect to inspect iris_blades, then compose_shader to generate a 3.5 second loop at 75% strength. Explain how to adapt the shape and show the source.

| Tool | Arguments |
| --- | --- |
| `list_effects` | Optional `query` searches names, groups and descriptions. |
| `read_effect` | `name` selects a raw block to edit. |
| `compose_shader` | `name` plus optional `seconds` (0.1–600), `scale` (0.01–100), `accent` (#RRGGBB) and `strength` (0–1). |

Duration controls normalized progress, scale changes local coordinates and accent sets a color. Effects only respond to the variables they use. For deeper changes, edit the returned source. Rebuild the server after changing the embedded catalog. Rendering requires your own Metal host.

## Use the files directly

Clone this repository and open it in a coding agent with local file access. Try this prompt.

> Read AGENTS.md and examples/silver_print.metal. Make a separate warm monochrome version that keeps the grain and preserves highlight detail. Keep the kernel arguments unchanged. Show me the diff, compile it if you have Metal, and tell me how to bind it in my host.

To compile the example on a Mac with the Metal toolchain installed, run

```sh
xcrun -sdk macosx metal -c examples/silver_print.metal -o /tmp/silver_print.air
```

The example exports `motionLayer`. Dispatch one thread per output pixel. Bind equally sized source and destination textures at indices 0 and 1, respectively. Supply time in seconds as a 32-bit float at buffer 1. This example ignores the text atlas and rectangles. For text effects, bind a red-channel glyph atlas at texture 2 and a buffer of pixel rectangles (float4 x, y, width, height) at buffer 0.

## Motion snippets

The [catalog](CATALOG.md) links to individual blocks in two source files. A block starts at a `// @name` comment and ends before the next marker. Compile a selected block inside the kernel. Multiple blocks can reuse the same local names in separate scopes.

1. Begin with the following declarations, then append `shaders/motion/math.metal` and `shaders/motion/stage.metal` in order.

   ```metal
   #include <metal_stdlib>
   using namespace metal;
   float aa(float);
   float hash(float2);
   ```

2. Replace `// MOTION_BODY` with the following scope and insert a block at the indicated line. This example loops every two seconds.

   ```metal
   {
       float u = fract(t / 2.f);
       float2 q = (uv - .5f) * size * (1080.f / min(size.x, size.y));
       float3 accent = lime, fx = c;
       int glyphID = 0;
       // Insert one catalog block here.
       c = mix(c, saturate(fx), win(0.f, 1.f, u));
   }
   ```

3. Compile the resulting source as a single Metal library. Check the first, middle and last frames in your host.

## Other shader sources

| Source | Integration |
| --- | --- |
| [Frame blending](shaders/platform/macos/blend.metal) | Standalone kernel. Bind two inputs and one output at textures 0–2, an int mode at buffer 0 and float progress from 0 to 1 at buffer 1. Try mode 0 for a dissolve or 13 for shutters. |
| [Anime](shaders/anime/anime.metal) | Separate library with vertex, fragment and compute stages. Requires host geometry and uniforms. |
| [Volta](shaders/volta/volta.metal) and [Aether](shaders/aether/aether.metal) | Append Aether to Volta in one source. The host manages simulation state, textures and pass scheduling. Compile separately from Anime because both export a kernel named develop. |
| [Film templates](shaders/films) | The stage takes a world, a detail block and numeric and color substitutions. The 10 worlds and 100 details are raw fragments. |
| [Director](shaders/director) and [motion studies](shaders/motion) | Source fragments that depend on host variables and timing. Use these as references when writing new effects. |

The standalone example, blend, Anime, combined Volta/Aether and 101 individual kernels generated by the MCP server compiled through the macOS Metal runtime. Visual output and the remaining templates have not been verified.

[MIT license](LICENSE)
