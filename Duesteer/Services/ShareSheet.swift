//
//  ShareSheet.swift
//  Duesteer
//
//  Created by Prashant Bhat on 06/06/26.
//


import SwiftUI
import UIKit

struct ShareSheet: UIViewControllerRepresentable {
    
    let items: [Any]
    
    func makeUIViewController(
        context: Context
    ) -> UIActivityViewController {
        
        let vc = UIActivityViewController(
            activityItems: items,
            applicationActivities: nil
        )
        
        return vc
    }
    
    func updateUIViewController(
        _ uiViewController: UIActivityViewController,
        context: Context
    ) { }
}
