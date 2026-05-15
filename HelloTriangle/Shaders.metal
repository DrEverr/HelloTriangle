//
//  Shaders.metal
//  HelloTriangle
//
//  Created by HeyImStas on 15/05/2026.
//

#include <metal_stdlib>

using namespace metal;

struct Vertex {
    float2 position;
    float4 color;
};

struct VertexOut {
    float4 position [[position]];
    float4 color;
};

vertex VertexOut vertex_main(uint vertexID [[vertex_id]],
                             constant Vertex *vertecies [[buffer(0)]],
                             constant float2x2 &transform [[buffer(1)]])
{
    float2 rotated = transform * vertecies[vertexID].position;
    
    VertexOut out;
    out.position = float4(rotated, 0.0, 1.0);
    out.color = vertecies[vertexID].color;
    return out;
}

fragment float4 fragment_main(VertexOut in [[stage_in]])
{
    return in.color;
}
