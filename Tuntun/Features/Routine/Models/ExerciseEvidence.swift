//
//  ExerciseEvidence.swift
//  Tuntun
//
//  Created by dimaswisodewo on 01/12/2026.
//

import Foundation

// MARK: - Values

/// One published paper, guideline or document, cited by its English title as published.
struct EvidenceSource: Hashable, Identifiable {
    let title: String
    let url: URL
    /// Where the paper is listed, such as "PubMed" or "Cochrane".
    let publisher: String
    /// Publication year, only where it was verified against the record; nil otherwise.
    let year: Int?

    var id: URL {
        url
    }

    /// "PubMed · 2009", or the publisher alone when the year is unknown.
    var detail: String {
        guard let year else {
            return publisher
        }

        return "\(publisher) · \(year)"
    }

    /// Every address below is a literal checked at review time, so a bad one is a programming error.
    fileprivate init(
        _ title: String,
        _ address: String,
        publisher: String,
        year: Int?
    ) {
        self.title = title
        self.url = URL(string: address)!
        self.publisher = publisher
        self.year = year
    }
}

/// One exercise, session step or progress figure with a short reason and its sources.
struct EvidenceTopic: Identifiable {
    let id: String
    /// String Catalog key of the topic's name; an exercise reuses its own title key.
    let titleKey: String
    /// String Catalog key of the plain-language reason and what the evidence does not prove.
    let summaryKey: String
    let sources: [EvidenceSource]

    fileprivate init(
        _ id: String,
        titleKey: String? = nil,
        sources: [EvidenceSource]
    ) {
        self.id = id
        self.titleKey = titleKey ?? "evidence.topic.\(id).title"
        self.summaryKey = "evidence.topic.\(id).summary"
        self.sources = sources
    }
}

/// The parts of the sources page, in the order of the App Review evidence response
/// (Documentation/AppReviewEvidence.md).
enum EvidenceGroup: String, CaseIterable, Identifiable {
    case exercises
    case sessionFlow
    case progress
    case limitations

    var id: Self {
        self
    }

    var titleKey: String {
        "evidence.group.\(rawValue)"
    }

    var topics: [EvidenceTopic] {
        switch self {
        case .exercises:
            return ExerciseEvidence.exerciseTopics
        case .sessionFlow:
            return ExerciseEvidence.sessionFlowTopics
        case .progress:
            return ExerciseEvidence.progressTopics
        case .limitations:
            return [ExerciseEvidence.measurement, ExerciseEvidence.safety]
        }
    }
}

// MARK: - Catalog

/// The scientific sources behind each exercise, session step and progress figure. The cited
/// literature supports the rehabilitation principles and movement categories; it does not
/// validate Tuntun's tracking, thresholds or outcomes, and the topic summaries say so.
enum ExerciseEvidence {
    /// The topic of one plan exercise, by the plan's item ID.
    static func topic(forExerciseID id: String) -> EvidenceTopic? {
        exerciseTopics.first { $0.id == id }
    }

    /// Any topic by its ID, for the sources page.
    static func topic(id: String) -> EvidenceTopic? {
        EvidenceGroup.allCases
            .lazy
            .flatMap(\.topics)
            .first { $0.id == id }
    }

    /// The distinct papers behind several topics, in first-cited order, for "Based on N studies".
    static func uniqueSources(of topics: [EvidenceTopic]) -> [EvidenceSource] {
        var seen: Set<URL> = []

        return topics
            .flatMap(\.sources)
            .filter { seen.insert($0.url).inserted }
    }

    // MARK: Exercises

    static let exerciseTopics: [EvidenceTopic] = [
        EvidenceTopic(
            FingerExercise.opposition.rawValue,
            titleKey: FingerExercise.opposition.title,
            sources: [grasp, fingerTracking, fingerIndividuation, manualDexterity]
        ),
        EvidenceTopic(
            TherapyKind.elbowBend.rawValue,
            titleKey: "session." + TherapyKind.elbowBend.rawValue,
            sources: [ahaGuidelines, physicalTherapyEvidence, kinematicReview]
        ),
        EvidenceTopic(
            FingerExercise.fullFist.rawValue,
            titleKey: FingerExercise.fullFist.title,
            sources: [grasp, extensionSplint, dexterousTaskTraining, reachToGraspReview]
        ),
        EvidenceTopic(
            FingerExercise.hookFist.rawValue,
            titleKey: FingerExercise.hookFist.title,
            sources: [fingerIndividuation, multifingerCoordination, fingerCoordinationTechnique, reachToGraspReview]
        ),
        EvidenceTopic(
            FingerExercise.spreading.rawValue,
            titleKey: FingerExercise.spreading.title,
            sources: [fingerIndividuation, manualDexterity, multifingerCoordination, grasp]
        ),
        EvidenceTopic(
            FingerExercise.extensionSequence.rawValue,
            titleKey: FingerExercise.extensionSequence.title,
            sources: [fingerTracking, fingerIndividuation, manualDexterity, extensionSplint]
        ),
        EvidenceTopic(
            FingerExercise.forearmRotation.rawValue,
            titleKey: FingerExercise.forearmRotation.title,
            sources: [nicePronationSupination, ahaGuidelines, activityBasedTraining]
        ),
        EvidenceTopic(
            TherapyKind.armRaise.rawValue,
            titleKey: "session." + TherapyKind.armRaise.rawValue,
            sources: [scapuloHumeralTraining, scapularPatterns, ahaGuidelines]
        ),
        EvidenceTopic(
            TherapyKind.directionalReach.rawValue,
            titleKey: "session." + TherapyKind.directionalReach.rawValue,
            sources: [sittingTraining, homeReachToGrasp, ahaGuidelines]
        ),
        EvidenceTopic(
            BalanceExercise.crossMidline.rawValue,
            titleKey: BalanceExercise.crossMidline.key("title"),
            sources: [trunkUse, trunkRestraintTraining, trunkRestraintReview, trunkTrainingReview]
        ),
        EvidenceTopic(
            BalanceExercise.externalRotation.rawValue,
            titleKey: BalanceExercise.externalRotation.key("title"),
            sources: [externalRotationPositioning, scapuloHumeralTraining, scapularPatterns]
        ),
        EvidenceTopic(
            BalanceExercise.internalRotation.rawValue,
            titleKey: BalanceExercise.internalRotation.key("title"),
            sources: [ahaGuidelines, activityBasedTraining, scapularPatterns]
        ),
        EvidenceTopic(
            BalanceExercise.shoulderFlexion.rawValue,
            titleKey: BalanceExercise.shoulderFlexion.key("title"),
            sources: [scapularPatterns, scapuloHumeralTraining, externalRotationPositioning]
        ),
        EvidenceTopic(
            BalanceExercise.sitToStand.rawValue,
            titleKey: BalanceExercise.sitToStand.key("title"),
            sources: [sitToStandCochrane, sitToStandIntensive, sitToStandMeta]
        ),
        EvidenceTopic(
            TherapyKind.foldTowel.rawValue,
            titleKey: "session." + TherapyKind.foldTowel.rawValue,
            sources: [ahaGuidelines, activityBasedTraining, assistiveDevices]
        ),
    ]

    // MARK: Session flow

    static let sessionFlowTopics: [EvidenceTopic] = [
        EvidenceTopic("demonstration", sources: [actionObservationReview, actionObservationCochrane, actionObservationTrial]),
        EvidenceTopic("readiness", sources: [ahaGuidelines, markerlessCapture]),
        EvidenceTopic("calibration", sources: [ahaGuidelines, motorLearning, kinematicReview]),
        EvidenceTopic("repetitionCycle", sources: [ahaGuidelines, physicalTherapyEvidence, practiceAmounts]),
        EvidenceTopic("setsAndRepetitions", sources: [doseResponse, practiceAmounts, timingAndDose, trainingIntensity]),
        EvidenceTopic("rest", sources: [fatigueGuideline, motorLearning]),
        EvidenceTopic("sideSelection", sources: [ahaGuidelines, bilateralSuccessFactors, bilateralReview]),
        EvidenceTopic("feedback", sources: [feedbackReview, auditoryFeedback]),
        EvidenceTopic("summary", sources: [videoReminders, selfManagedRehabilitation, adherenceStrategies, adherenceAssessment]),
    ]

    // MARK: Progress

    static let progressTopics: [EvidenceTopic] = [
        EvidenceTopic("completedExercises", sources: [adherenceStrategies, adherenceAssessment, selfManagedRehabilitation]),
        EvidenceTopic("repetitionsAndSets", sources: [doseResponse, practiceAmounts, trainingIntensity]),
        EvidenceTopic("practiceTime", sources: [doseResponse, practiceRepetitions]),
        EvidenceTopic("repetitionDuration", sources: [kinematicReview, kinematicResponsiveness]),
        EvidenceTopic("observedAngle", sources: [markerlessCapture, kinematicReview, kinematicResponsiveness]),
        EvidenceTopic("practiceHistory", sources: [adherenceStrategies, selfManagedRehabilitation, videoReminders]),
        EvidenceTopic("keyRepetitions", sources: [kinematicReview, kinematicResponsiveness]),
        EvidenceTopic("trend", sources: [movementQualityOverTime, kinematicReview]),
        EvidenceTopic("consistency", sources: [kinematicReview, fatigueGuideline]),
        EvidenceTopic("crossMidlineDwell", sources: [trunkUse, trunkRestraintTraining, trunkRestraintReview]),
        EvidenceTopic("smoothness", sources: [movementSmoothness, kinematicReview, movementQualityOverTime]),
    ]

    // MARK: Limitations

    /// Camera tracking is exercise guidance, not a medical measurement. Shown beside every
    /// exercise's own sources in History, whose detail panel shows camera-derived figures.
    static let measurement = EvidenceTopic(
        "measurement",
        sources: [markerlessCapture, kinematicReview, appReviewGuidelines]
    )

    /// Safety and professional oversight.
    static let safety = EvidenceTopic(
        "safety",
        sources: [ahaGuidelines, strokeGuideline, scapularPatterns, appReviewGuidelines]
    )

    // MARK: - Sources

    private static let grasp = EvidenceSource(
        "A self-administered Graded Repetitive Arm Supplementary Program (GRASP): multi-site randomized controlled trial",
        "https://pubmed.ncbi.nlm.nih.gov/19359633/",
        publisher: "PubMed",
        year: 2009
    )
    private static let fingerTracking = EvidenceSource(
        "Comparison of finger tracking versus simple movement training via telerehabilitation after stroke",
        "https://pubmed.ncbi.nlm.nih.gov/17351083/",
        publisher: "PubMed",
        year: 2007
    )
    private static let fingerIndividuation = EvidenceSource(
        "Training finger individuation with a mechatronic–virtual reality system after stroke",
        "https://pubmed.ncbi.nlm.nih.gov/25542201/",
        publisher: "PubMed",
        year: 2014
    )
    private static let manualDexterity = EvidenceSource(
        "Interactive manual-dexterity training after stroke: pilot randomized controlled trial",
        "https://pubmed.ncbi.nlm.nih.gov/37464404/",
        publisher: "PubMed",
        year: 2023
    )
    private static let ahaGuidelines = EvidenceSource(
        "AHA/ASA Guidelines for Adult Stroke Rehabilitation and Recovery",
        "https://www.ahajournals.org/doi/full/10.1161/STR.0000000000000098",
        publisher: "AHA/ASA",
        year: 2016
    )
    private static let physicalTherapyEvidence = EvidenceSource(
        "What Is the Evidence for Physical Therapy Poststroke? Systematic review and meta-analysis",
        "https://pubmed.ncbi.nlm.nih.gov/24505342/",
        publisher: "PubMed",
        year: 2014
    )
    private static let kinematicReview = EvidenceSource(
        "Systematic Review on Kinematic Assessments of Upper Limb Movements After Stroke",
        "https://pubmed.ncbi.nlm.nih.gov/30776997/",
        publisher: "PubMed",
        year: 2019
    )
    private static let extensionSplint = EvidenceSource(
        "Effect of task-specific training and wrist–finger extension splint on hand function after stroke",
        "https://pubmed.ncbi.nlm.nih.gov/28946577/",
        publisher: "PubMed",
        year: 2017
    )
    private static let dexterousTaskTraining = EvidenceSource(
        "Task-oriented training on dexterous hand movements after stroke",
        "https://pubmed.ncbi.nlm.nih.gov/35881414/",
        publisher: "PubMed",
        year: 2024
    )
    private static let reachToGraspReview = EvidenceSource(
        "Reach-to-grasp coordination interventions after stroke: systematic review",
        "https://pubmed.ncbi.nlm.nih.gov/22672598/",
        publisher: "PubMed",
        year: 2012
    )
    private static let multifingerCoordination = EvidenceSource(
        "Pushing the Rehabilitation Boundaries: multifinger coordination training in chronic stroke",
        "https://pubmed.ncbi.nlm.nih.gov/32845230/",
        publisher: "PubMed",
        year: 2020
    )
    private static let fingerCoordinationTechnique = EvidenceSource(
        "A technique to train finger coordination and independence after stroke",
        "https://pubmed.ncbi.nlm.nih.gov/20370489/",
        publisher: "PubMed",
        year: 2010
    )
    private static let nicePronationSupination = EvidenceSource(
        "NICE Stroke rehabilitation evidence review: functional tasks involving pronation–supination",
        "https://www.ncbi.nlm.nih.gov/books/NBK601177/",
        publisher: "NICE",
        year: nil
    )
    private static let activityBasedTraining = EvidenceSource(
        "Activity-Based Task-Oriented Training for Upper Extremity Recovery: systematic review",
        "https://pubmed.ncbi.nlm.nih.gov/38393992/",
        publisher: "PubMed",
        year: 2024
    )
    private static let scapuloHumeralTraining = EvidenceSource(
        "Effects of scapulo-humeral training after stroke: randomized controlled trial",
        "https://pubmed.ncbi.nlm.nih.gov/38194359/",
        publisher: "PubMed",
        year: 2024
    )
    private static let scapularPatterns = EvidenceSource(
        "Scapular and humeral movement patterns during range-of-motion exercises after stroke",
        "https://pubmed.ncbi.nlm.nih.gov/21475080/",
        publisher: "PubMed",
        year: 2011
    )
    private static let sittingTraining = EvidenceSource(
        "Sitting training early after stroke improves sitting ability and quality",
        "https://pubmed.ncbi.nlm.nih.gov/17535145/",
        publisher: "PubMed",
        year: 2007
    )
    private static let homeReachToGrasp = EvidenceSource(
        "Home-based reach-to-grasp training after stroke: pilot randomized controlled trial",
        "https://pubmed.ncbi.nlm.nih.gov/27470470/",
        publisher: "PubMed",
        year: 2017
    )
    private static let trunkUse = EvidenceSource(
        "Use of the trunk for reaching targets in adult hemiparesis",
        "https://pubmed.ncbi.nlm.nih.gov/11880893/",
        publisher: "PubMed",
        year: 2002
    )
    private static let trunkRestraintTraining = EvidenceSource(
        "Task-specific training with trunk restraint on arm recovery after stroke",
        "https://pubmed.ncbi.nlm.nih.gov/16339469/",
        publisher: "PubMed",
        year: 2006
    )
    private static let trunkRestraintReview = EvidenceSource(
        "Trunk restraint to promote upper-extremity recovery: systematic review and meta-analysis",
        "https://pubmed.ncbi.nlm.nih.gov/24515929/",
        publisher: "PubMed",
        year: 2014
    )
    private static let trunkTrainingReview = EvidenceSource(
        "Trunk training exercises after stroke: systematic review",
        "https://pubmed.ncbi.nlm.nih.gov/24018373/",
        publisher: "PubMed",
        year: 2013
    )
    private static let externalRotationPositioning = EvidenceSource(
        "Thirty minutes of positioning reduces shoulder external-rotation contracture after stroke",
        "https://pubmed.ncbi.nlm.nih.gov/15706548/",
        publisher: "PubMed",
        year: 2005
    )
    private static let sitToStandCochrane = EvidenceSource(
        "Interventions for improving sit-to-stand ability following stroke: Cochrane review",
        "https://pubmed.ncbi.nlm.nih.gov/24859467/",
        publisher: "PubMed",
        year: 2014
    )
    private static let sitToStandIntensive = EvidenceSource(
        "Intensive sit-to-stand training after stroke: randomized trial",
        "https://pubmed.ncbi.nlm.nih.gov/31227279/",
        publisher: "PubMed",
        year: 2019
    )
    private static let sitToStandMeta = EvidenceSource(
        "Sit-to-stand training after stroke: systematic review and meta-analysis",
        "https://pubmed.ncbi.nlm.nih.gov/41204573/",
        publisher: "PubMed",
        year: 2025
    )
    private static let assistiveDevices = EvidenceSource(
        "Effectiveness of task-specific training using assistive devices and usual care",
        "https://pubmed.ncbi.nlm.nih.gov/34788166/",
        publisher: "PubMed",
        year: 2023
    )
    private static let actionObservationReview = EvidenceSource(
        "Action observation therapy after stroke: systematic review and meta-analysis",
        "https://pubmed.ncbi.nlm.nih.gov/30977387/",
        publisher: "PubMed",
        year: 2019
    )
    private static let actionObservationCochrane = EvidenceSource(
        "Action observation for upper-limb rehabilitation after stroke: Cochrane review",
        "https://doi.org/10.1002/14651858.CD011887.pub3",
        publisher: "Cochrane",
        year: nil
    )
    private static let actionObservationTrial = EvidenceSource(
        "Clinical relevance of action observation in upper-limb stroke rehabilitation: randomized trial",
        "https://pubmed.ncbi.nlm.nih.gov/22235059/",
        publisher: "PubMed",
        year: 2012
    )
    private static let markerlessCapture = EvidenceSource(
        "Applications and limitations of markerless motion capture for clinical biomechanics",
        "https://pmc.ncbi.nlm.nih.gov/articles/PMC8884063/",
        publisher: "PMC",
        year: 2022
    )
    private static let motorLearning = EvidenceSource(
        "Applying principles of motor learning and control to upper-extremity rehabilitation",
        "https://pmc.ncbi.nlm.nih.gov/articles/PMC3773509/",
        publisher: "PMC",
        year: 2013
    )
    private static let practiceAmounts = EvidenceSource(
        "Observation of amounts of movement practice during stroke rehabilitation",
        "https://pubmed.ncbi.nlm.nih.gov/19801058/",
        publisher: "PubMed",
        year: 2009
    )
    private static let doseResponse = EvidenceSource(
        "Is More Better? Dose–response relationships in stroke rehabilitation",
        "https://pubmed.ncbi.nlm.nih.gov/24867924/",
        publisher: "PubMed",
        year: 2014
    )
    private static let timingAndDose = EvidenceSource(
        "Timing and Dose of Upper-Limb Motor Intervention After Stroke",
        "https://pubmed.ncbi.nlm.nih.gov/34601901/",
        publisher: "PubMed",
        year: 2021
    )
    private static let trainingIntensity = EvidenceSource(
        "Intensity of task-specific training after stroke: systematic review and meta-analysis",
        "https://pubmed.ncbi.nlm.nih.gov/40576954/",
        publisher: "PubMed",
        year: 2025
    )
    private static let fatigueGuideline = EvidenceSource(
        "National Clinical Guideline for Stroke: fatigue, pacing, and rest",
        "https://www.strokeguideline.org/chapter/motor-recovery-and-physical-effects-of-stroke/?id=301",
        publisher: "National Clinical Guideline for Stroke",
        year: nil
    )
    private static let bilateralSuccessFactors = EvidenceSource(
        "Effectiveness and success factors of bilateral arm training after stroke",
        "https://pmc.ncbi.nlm.nih.gov/articles/PMC9082277/",
        publisher: "PMC",
        year: 2022
    )
    private static let bilateralReview = EvidenceSource(
        "Task-based bilateral arm training after stroke: systematic review and meta-analysis",
        "https://pubmed.ncbi.nlm.nih.gov/37148628/",
        publisher: "PubMed",
        year: 2023
    )
    private static let feedbackReview = EvidenceSource(
        "Nature, timing, frequency and type of augmented feedback after stroke: systematic review",
        "https://pubmed.ncbi.nlm.nih.gov/20345249/",
        publisher: "PubMed",
        year: 2010
    )
    private static let auditoryFeedback = EvidenceSource(
        "Augmented auditory feedback for reaching after stroke",
        "https://pubmed.ncbi.nlm.nih.gov/26314746/",
        publisher: "PubMed",
        year: 2016
    )
    private static let videoReminders = EvidenceSource(
        "Video and automated reminders versus paper home exercise after stroke",
        "https://pubmed.ncbi.nlm.nih.gov/27920262/",
        publisher: "PubMed",
        year: 2017
    )
    private static let selfManagedRehabilitation = EvidenceSource(
        "Home-based self-managed rehabilitation interventions after stroke",
        "https://pmc.ncbi.nlm.nih.gov/articles/PMC9932529/",
        publisher: "PMC",
        year: 2023
    )
    private static let adherenceStrategies = EvidenceSource(
        "Strategies to support home-based exercise adherence after stroke",
        "https://bmjopen.bmj.com/content/12/1/e055946",
        publisher: "BMJ Open",
        year: 2022
    )
    private static let adherenceAssessment = EvidenceSource(
        "Assessing adherence to home physical-activity programs post-stroke",
        "https://pubmed.ncbi.nlm.nih.gov/32787644/",
        publisher: "PubMed",
        year: 2021
    )
    private static let practiceRepetitions = EvidenceSource(
        "Repetitions, duration and intensity of upper-limb practice after stroke",
        "https://pubmed.ncbi.nlm.nih.gov/32809895/",
        publisher: "PubMed",
        year: 2022
    )
    private static let kinematicResponsiveness = EvidenceSource(
        "Responsiveness of kinematic and clinical upper-limb measures after stroke",
        "https://pubmed.ncbi.nlm.nih.gov/32156646/",
        publisher: "PubMed",
        year: 2021
    )
    private static let movementQualityOverTime = EvidenceSource(
        "Impact of time on upper-limb movement quality after stroke",
        "https://pubmed.ncbi.nlm.nih.gov/24161273/",
        publisher: "PubMed",
        year: 2014
    )
    private static let movementSmoothness = EvidenceSource(
        "Movement Smoothness Changes during Stroke Recovery",
        "https://pmc.ncbi.nlm.nih.gov/articles/PMC6758113/",
        publisher: "PMC",
        year: 2002
    )
    private static let strokeGuideline = EvidenceSource(
        "National Clinical Guideline for Stroke",
        "https://www.strokeguideline.org/chapter/motor-recovery-and-physical-effects-of-stroke/",
        publisher: "National Clinical Guideline for Stroke",
        year: nil
    )
    private static let appReviewGuidelines = EvidenceSource(
        "Apple App Review Guidelines, Section 1.4.1",
        "https://developer.apple.com/app-store/review/guidelines/",
        publisher: "Apple",
        year: nil
    )
}
