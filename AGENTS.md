# Working with the shaders

Start with README.md and CATALOG.md. Pick a named block that fits the requested effect and read only that section plus its dependencies. Use examples/silver_print.metal for a complete compute kernel.

- Put new standalone variants in examples/ and give them descriptive filenames.
- Preserve texture and buffer indices unless the integration explicitly changes them. Guard output bounds and keep input reads in range.
- For type effects, ask for glyph atlas dimensions and rectangle layout if the host uses a different convention.
- Keep shaders in Metal Shading Language and the optional MCP adapter in Rust. Host integration belongs in the consuming project.
- Check compilation when possible. Report the entry point, required bindings, time units and any untested assumptions. Distinguish compiling from previewing rendered frames.
