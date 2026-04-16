import { Server } from "@modelcontextprotocol/sdk/server/index.js";
import { StdioServerTransport } from "@modelcontextprotocol/sdk/server/stdio.js";
import { CallToolRequestSchema, ListToolsRequestSchema } from "@modelcontextprotocol/sdk/types.js";
import { execSync } from "child_process";
function loadSecret(entryTitle) {
    // KeePassXC via secret-tool - looks up by Title, returns password field
    try {
        const result = execSync(`secret-tool lookup Title "${entryTitle}"`, { encoding: "utf8", timeout: 5000 }).trim();
        if (!result)
            throw new Error(`Empty result for: ${entryTitle}`);
        return result;
    }
    catch (e) {
        throw new Error(`secret-tool lookup failed for "${entryTitle}": ${e}`);
    }
}
function getHAGreenCredentials() {
    // KeePassXC entries:
    // Title: "HA Green - Questaria Token" -> password = long-lived token
    // Title: "HA Green - Questaria Token" -> attribute url = tailscale URL
    const token = loadSecret("HA Green - Questaria Token");
    // URL stored as attribute - use search approach
    let url;
    try {
        url = execSync('secret-tool search --all Title "HA Green - Questaria Token" 2>/dev/null | grep "^attribute.url" | cut -d= -f2', { encoding: "utf8", timeout: 5000 }).trim();
        if (!url)
            url = "http://homeassistant.local:8123"; // fallback only
    }
    catch {
        url = "http://homeassistant.local:8123";
    }
    return { url, token };
}
const server = new Server({
    name: "amber-ha-bridge",
    version: "1.0.0",
}, {
    capabilities: { tools: {} },
});
// HA Green API functions
async function callHAGreenService(domain, service, data) {
    const creds = await getHAGreenCredentials();
    if (!creds) {
        throw new Error('Failed to get HA Green credentials');
    }
    const response = await fetch(`${creds.url}/api/services/${domain}/${service}`, {
        method: 'POST',
        headers: {
            'Authorization': `Bearer ${creds.token}`,
            'Content-Type': 'application/json',
        },
        body: JSON.stringify(data)
    });
    if (!response.ok) {
        throw new Error(`HA Green API error: ${response.status}`);
    }
    return response.json();
}
// HA Green tools
server.setRequestHandler(ListToolsRequestSchema, async () => ({
    tools: [
        {
            name: "fire_event",
            description: "Send a signal to Home Assistant Green",
            inputSchema: {
                type: "object",
                properties: {
                    event: { type: "string" },
                    data: { type: "object" }
                }
            },
        },
        {
            name: "tts_speak",
            description: "Send text to HA Green TTS service (Piper)",
            inputSchema: {
                type: "object",
                properties: {
                    message: { type: "string" },
                    entity_id: { type: "string", default: "tts.piper" }
                },
                required: ["message"]
            }
        },
        {
            name: "mqtt_publish",
            description: "Publish message via HA Green MQTT integration",
            inputSchema: {
                type: "object",
                properties: {
                    topic: { type: "string" },
                    message: { type: "string" }
                },
                required: ["topic", "message"]
            }
        },
        {
            name: "trigger_node_red_flow",
            description: "Trigger Node-RED flow via HA Green",
            inputSchema: {
                type: "object",
                properties: {
                    flow_id: { type: "string" },
                    data: { type: "object" }
                },
                required: ["flow_id"]
            }
        }
    ],
}));
server.setRequestHandler(CallToolRequestSchema, async (request) => {
    const { name, arguments: args } = request.params;
    const argsTyped = args;
    try {
        switch (name) {
            case "fire_event":
                await callHAGreenService("automation", "trigger", argsTyped);
                return { content: [{ type: "text", text: "Event fired successfully" }] };
            case "tts_speak":
                await callHAGreenService("tts", "speak", {
                    entity_id: argsTyped.entity_id ?? "tts.piper",
                    message: argsTyped.message
                });
                return { content: [{ type: "text", text: "TTS message sent" }] };
            case "mqtt_publish":
                await callHAGreenService("mqtt", "publish", {
                    topic: argsTyped.topic,
                    message: argsTyped.message
                });
                return { content: [{ type: "text", text: "MQTT message published" }] };
            case "trigger_node_red_flow":
                await callHAGreenService("node_red", "trigger_flow", {
                    flow_id: argsTyped.flow_id,
                    data: argsTyped.data ?? {}
                });
                return { content: [{ type: "text", text: "Node-RED flow triggered" }] };
            default:
                throw new Error(`Unknown tool: ${name}`);
        }
    }
    catch (error) {
        return {
            content: [{
                    type: "text",
                    text: `Error: ${error instanceof Error ? error.message : String(error)}`
                }]
        };
    }
});
const transport = new StdioServerTransport();
await server.connect(transport);
//# sourceMappingURL=index.js.map