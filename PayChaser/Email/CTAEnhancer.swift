//
//  CTAEnhancer.swift
//  PayChaser
//
//  Created by Prashant Bhat on 05/05/26.
//

func enhanceCTA(
    _ t: EmailTemplate,
    stage: EscalationStage
) -> EmailTemplate {

    var template = t

    if stage == .formalDemandLetter {
        template.cta = "Please confirm payment or respond today so we can decide next steps."
    }

    return template
}
