//
//  MetalView.swift
//  HelloTriangle
//
//  Created by HeyImStas on 14/05/2026.
//

import SwiftUI
import MetalKit

struct MetalView: NSViewRepresentable {
    func makeCoordinator() -> Renderer {
        return Renderer()
    }
    
    func makeNSView(context: Context) -> MTKView {
        let click = NSClickGestureRecognizer(
            target: context.coordinator,
            action: #selector(Renderer.toggleRotation)
        )
        
        let view = MTKView()
        view.device = MTLCreateSystemDefaultDevice()
        view.delegate = context.coordinator
        // view.clearColor = .init(red: 0.75, green: 0.75, blue: 0.75, alpha: 1.0)
        view.addGestureRecognizer(click)
        
        return view
    }
    
    func updateNSView(_ nsView: MTKView, context: Context) {}
}
