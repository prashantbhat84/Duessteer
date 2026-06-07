//
//  PauseReason+UI.swift
//  PayChaser
//
//  Created by Prashant Bhat on 23/04/26.
//

extension Invoice.PauseReason {
    var displayText: String {
        switch self {
        case .clientRequestedExtension:
            return StaticContent.InvoiceDetail.pauseReasonClientRequest
        case .dispute:
            return StaticContent.InvoiceDetail.pauseReasonDispute
        case .manual:
            return StaticContent.InvoiceDetail.pauseReasonManual
        case .internalHold:
            return StaticContent.InvoiceDetail.pauseReasonInternalHold
        }
    }

    var shortLabel: String {
        switch self {
        case .clientRequestedExtension:
            return StaticContent.InvoiceDetail.pauseReasonClientRequestShortLabel
        case .dispute:
            return StaticContent.InvoiceDetail.pauseReasonDisputeShortLabel
        case .manual:
            return StaticContent.InvoiceDetail.pauseReasonManualShortLabel
        case .internalHold:
            return StaticContent.InvoiceDetail.pauseReasonInternalHoldShortLabel
        }
    }
}
