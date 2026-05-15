//
//  Renderer.swift
//  HelloTriangle
//
//  Created by HeyImStas on 14/05/2026.
//

import MetalKit

struct Vertex {
    var position: SIMD2<Float>
    var color: SIMD4<Float>
}

let r: Float = 0.7
let verticies: [Vertex] = [
    Vertex(
        position: [
            r * cos(.pi / 2),
            r * sin(.pi / 2)
        ],
        color: [1, 0, 0, 1]
    ),
    Vertex(
        position: [
            r * cos(.pi / 2 + 2 * Float.pi / 3),
            r * sin(.pi / 2 + 2 * Float.pi / 3)
        ],
        color: [0, 1, 0, 1]
    ),
    Vertex(
        position: [
            r * cos(.pi / 2 + 4 * Float.pi / 3),
            r * sin(.pi / 2 + 4 * Float.pi / 3)
        ],
        color: [0, 0, 1, 1]
    )
]

class Renderer: NSObject, MTKViewDelegate {
    let device: MTLDevice
    let commandQueue: any MTL4CommandQueue
    var commandAllocator: MTL4CommandAllocator
    let commandBuffer: MTL4CommandBuffer
    var transformBuffer: any MTLBuffer
    let pipelineState: any MTLRenderPipelineState
    let argumentTable: any MTL4ArgumentTable
    var isRotating: Bool = true
    var currentAngle: Float = 0.0
    var pauseTime: Double = 0.0
    var timeOffset: Double = 0.0
    
    override init() {
        var matrix = float2x2(1)
        
        guard let d = MTLCreateSystemDefaultDevice(),
              let queue = d.makeMTL4CommandQueue(),
              let cmdBuffer = d.makeCommandBuffer(),
              let alloc = d.makeCommandAllocator(),
              let library = d.makeDefaultLibrary(),
              let compiler = try? d.makeCompiler(descriptor: MTL4CompilerDescriptor()),
              let state = try? makePipelineState(compiler: compiler, library: library),
              let vBuffer = d.makeBuffer(
                bytes: verticies,
                length: verticies.count * MemoryLayout<Vertex>.stride,
                options: .storageModeShared
              ),
              let tBuffer = d.makeBuffer(
                bytes: &matrix,
                length: MemoryLayout<float2x2>.stride,
                options: .storageModeShared
              ),
              let argsTable = try? makeArgumentTable(device: d, vBuffer: vBuffer, tBuffer: tBuffer)
        else {
          fatalError("unable to create metal artifacts")
        }
        self.device = d
        self.commandQueue = queue
        self.commandBuffer = cmdBuffer
        self.commandAllocator = alloc
        self.transformBuffer = tBuffer
        self.pipelineState = state
        self.argumentTable = argsTable
        
        super.init()
    }
    
    func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {}
    
    func draw(in view: MTKView) {
        if isRotating {
            currentAngle = Float(CACurrentMediaTime() - timeOffset)
        }
        let c = cos(currentAngle)
        let s = sin(currentAngle)
        let matrix = float2x2(columns: (SIMD2(c, -s), SIMD2(s, c)))
        transformBuffer.contents().storeBytes(of: matrix, as: float2x2.self)
        
        guard let drawable = view.currentDrawable else { return }
        commandBuffer.beginCommandBuffer(allocator: commandAllocator)
        guard let descriptor = view.currentMTL4RenderPassDescriptor,
              let encoder = commandBuffer.makeRenderCommandEncoder(descriptor: descriptor)
        else {
            fatalError("unable to create encoder")
        }
        
        // drawing here
        encoder.setRenderPipelineState(pipelineState)
        encoder.setArgumentTable(argumentTable, stages: .vertex)
        encoder.drawPrimitives(primitiveType: .triangle, vertexStart: 0, vertexCount: 3)
        
        encoder.endEncoding()
        commandBuffer.endCommandBuffer()
        commandQueue.waitForDrawable(drawable)
        commandQueue.commit([commandBuffer])
        commandQueue.signalDrawable(drawable)
        drawable.present()
    }
    
    @objc func toggleRotation() {
        if isRotating {
            pauseTime = CACurrentMediaTime()
        } else {
            timeOffset += CACurrentMediaTime() - pauseTime
        }
        isRotating.toggle()
    }
}

func makePipelineState(compiler: MTL4Compiler, library: MTLLibrary) throws -> MTLRenderPipelineState {
  let pipelineDescriptor = MTL4RenderPipelineDescriptor()
  // The vertex shader.
  let vertexFDescriptor = MTL4LibraryFunctionDescriptor()
  vertexFDescriptor.name = "vertex_main"
  vertexFDescriptor.library = library
  // The fragment shader.
  let fragmentFDescriptor = MTL4LibraryFunctionDescriptor()
  fragmentFDescriptor.name = "fragment_main"
  fragmentFDescriptor.library = library
  pipelineDescriptor.vertexFunctionDescriptor = vertexFDescriptor
  pipelineDescriptor.fragmentFunctionDescriptor = fragmentFDescriptor
  // The pixel format.
  pipelineDescriptor.colorAttachments[0].pixelFormat = .bgra8Unorm

  return try compiler.makeRenderPipelineState(descriptor: pipelineDescriptor)
}

func makeArgumentTable(device: MTLDevice, vBuffer: MTLBuffer, tBuffer: MTLBuffer) throws -> MTL4ArgumentTable {
    let argTableDesc = MTL4ArgumentTableDescriptor()
    argTableDesc.maxBufferBindCount = 2
    let argTable = try device.makeArgumentTable(descriptor: argTableDesc)
    argTable.setAddress(vBuffer.gpuAddress, index: 0)
    argTable.setAddress(tBuffer.gpuAddress, index: 1)
    return argTable
}
