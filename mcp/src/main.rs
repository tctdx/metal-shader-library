//! Local stdio adapter. Only built-in shader fragments enter the generated source.
use serde_json::{Value as V, json};
use std::io::{self, BufRead, Write};

const STAGE: &str = include_str!("../../shaders/motion/stage.metal");
const MATH: &str = include_str!("../../shaders/motion/math.metal");

fn catalog() -> impl Iterator<Item = (&'static str, &'static str, &'static str)> {
    [
        include_str!("../../shaders/motion/animations.metal"),
        include_str!("../../shaders/motion/effects.metal"),
    ]
    .into_iter()
    .flat_map(|file| file.split("// @").skip(1))
    .map(|block| {
        let (header, code) = block.split_once('\n').unwrap();
        let (name, description) = header.split_once(' ').unwrap();
        (name, description, code)
    })
}

fn tools() -> V {
    let name = json!({"type":"string","description":"Exact identifier from list_effects"});
    json!({"tools":[
        {"name":"list_effects","description":"Search the embedded Metal catalog by name, group or description.",
         "inputSchema":{"type":"object","properties":{"query":{"type":"string"}},"additionalProperties":false}},
        {"name":"read_effect","description":"Read one raw Metal block for editing.",
         "inputSchema":{"type":"object","properties":{"name":name},"required":["name"],"additionalProperties":false}},
        {"name":"compose_shader","description":"Return complete motionLayer Metal source. Text effects require a glyph atlas. Does not write or run code.",
         "inputSchema":{"type":"object","properties":{"name":name,
          "seconds":{"type":"number","minimum":0.1,"maximum":600,"default":2},
          "strength":{"type":"number","minimum":0,"maximum":1,"default":1},
          "scale":{"type":"number","minimum":0.01,"maximum":100,"default":1},
          "accent":{"type":"string","pattern":"^#[0-9a-fA-F]{6}$","default":"#D4FF33"}},
          "required":["name"],"additionalProperties":false}}
    ]})
}

fn call(tool: &str, a: &V) -> Result<String, &'static str> {
    let args = a.as_object().ok_or("Expected an object")?;
    let allowed = match tool {
        "list_effects" => &["query"][..],
        "read_effect" => &["name"],
        "compose_shader" => &["name", "seconds", "strength", "scale", "accent"],
        _ => return Err("Unknown tool"),
    };
    if args.keys().any(|key| !allowed.contains(&key.as_str())) {
        return Err("Unknown argument");
    }
    if tool == "list_effects" {
        let query = args
            .get("query")
            .map_or(Some(""), V::as_str)
            .ok_or("Expected a text query")?
            .to_lowercase();
        let lines: Vec<_> = catalog()
            .map(|(name, desc, _)| format!("{name} {desc}"))
            .filter(|s| s.to_lowercase().contains(&query))
            .collect();
        return Ok(lines.join("\n"));
    }
    let (_, _, body) = catalog()
        .find(|(name, _, _)| Some(*name) == a["name"].as_str())
        .ok_or("Unknown effect. Call list_effects.")?;
    if tool == "read_effect" {
        return Ok(body.into());
    }
    let number = |key: &str, default: f64, min: f64, max: f64| {
        args.get(key)
            .map_or(Some(default), V::as_f64)
            .filter(|n| (min..=max).contains(n))
            .ok_or("Parameter outside schema range")
    };
    let seconds = number("seconds", 2., 0.1, 600.)?;
    let scale = number("scale", 1., 0.01, 100.)?;
    let strength = number("strength", 1., 0., 1.)?;
    let color = args
        .get("accent")
        .map_or(Some("#D4FF33"), V::as_str)
        .ok_or("Expected #RRGGBB")?;
    let hex = color
        .strip_prefix('#')
        .filter(|s| s.len() == 6 && s.bytes().all(|b| b.is_ascii_hexdigit()))
        .ok_or("Expected #RRGGBB")?;
    let rgb = u32::from_str_radix(hex, 16).unwrap();
    let (r, g, b) = (rgb >> 16, (rgb >> 8) & 255, rgb & 255);
    let block = format!(
        r#"{{
    float u=fract(t/{seconds:.9}f);
    float2 q=(uv-.5f)*size*(1080.f/min(size.x,size.y))/{scale:.9}f;
    float3 accent=float3({r},{g},{b})/255.f,fx=c;
    int glyphID=0;
    {body}
    c=mix(c,saturate(fx),{strength:.9}f);
}}"#
    );
    Ok(format!(
        "#include <metal_stdlib>\nusing namespace metal;\nfloat aa(float);float hash(float2);\n{MATH}\n{}",
        STAGE.replace("// MOTION_BODY", &block)
    ))
}

fn error(id: &V, code: i32, message: &str) -> V {
    json!({"jsonrpc":"2.0","id":id,"error":{"code":code,"message":message}})
}

fn handle(req: V) -> Option<V> {
    let id = &req["id"];
    if req["jsonrpc"] != "2.0" || !req["method"].is_string() {
        return Some(error(id, -32600, "Invalid request"));
    }
    req.get("id")?;
    let p = &req["params"];
    let result = match req["method"].as_str()? {
        "initialize" => json!({"protocolVersion":"2025-06-18","capabilities":{"tools":{}},
            "serverInfo":{"name":"metal-shader-mcp","version":env!("CARGO_PKG_VERSION")}}),
        "ping" => json!({}),
        "tools/list" => tools(),
        "tools/call" => {
            let Some(name) = p["name"].as_str() else {
                return Some(error(id, -32602, "Missing tool name"));
            };
            let result = call(name, p.get("arguments").unwrap_or(&json!({})));
            json!({"isError":result.is_err(),"content":[{"type":"text","text":result.unwrap_or_else(String::from)}]})
        }
        _ => return Some(error(id, -32601, "Method not found")),
    };
    Some(json!({"jsonrpc":"2.0","id":id,"result":result}))
}

fn main() -> io::Result<()> {
    let mut out = io::stdout().lock();
    for line in io::stdin().lock().lines() {
        let response = match serde_json::from_str(&line?) {
            Ok(req) => handle(req),
            Err(_) => Some(error(&V::Null, -32700, "Parse error")),
        };
        if let Some(value) = response {
            writeln!(out, "{value}")?;
            out.flush()?
        }
    }
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn catalog_is_unique_and_composable() {
        let mut names = std::collections::HashSet::new();
        for (name, _, body) in catalog() {
            assert!(names.insert(name));
            let shader = call("compose_shader", &json!({"name":name})).unwrap();
            assert!(shader.contains(body) && !shader.contains("// MOTION_BODY"));
        }
        assert_eq!(names.len(), 101);
    }
    #[test]
    fn validate_parameters() {
        for bad in [
            json!({"scale":0}),
            json!({"strength":2}),
            json!({"accent":"#12zz00"}),
            json!({"seconds":"1"}),
            json!({"path":"file"}),
        ] {
            let mut a = bad;
            a["name"] = json!("silver_print");
            assert!(call("compose_shader", &a).is_err());
        }
    }
    #[test]
    fn ignores_notifications() {
        assert!(handle(json!({"jsonrpc":"2.0","method":"notifications/initialized"})).is_none());
    }
}
