//
//  CTAEnhancer.swift
//  PayChaser
//
//  Created by Prashant Bhat on 05/05/26.
//

//func enhanceCTA(
//    _ t: EmailTemplate,
//    stage: EscalationStage
//) -> EmailTemplate {
//
//    var template = t
//
//    if stage == .formalDemandLetter {
//        template.cta = "Please confirm payment or provide a clear update on resolution."
//    }
//
//    return template
//}

func enhanceCTA(
    _ t: EmailTemplate,
    stage: EscalationStage
) -> EmailTemplate {

    var template = t

    if stage == .formalDemandLetter {
        template.cta = "Please confirm payment or provide a clear update on resolution. If I do not hear back, I will need to consider next steps."
    }

    return template
}
