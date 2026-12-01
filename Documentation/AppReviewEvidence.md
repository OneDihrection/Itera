<!-- AppReviewEvidence.md — Created by dimaswisodewo on 2026-11-29. Copied unchanged from the App Review evidence response; the in-app catalog is Tuntun/Features/Routine/Models/ExerciseEvidence.swift. -->

# Tuntun — Evidence Response for App Review

**Prepared:** 29 November 2026  
**Intended use:** supporting information for App Review and internal clinical review.  
**Population:** adults after stroke who have been advised that the selected exercises are appropriate for them, normally with caregiver assistance.  

## Opening response

Dear App Review Team,

Thank you for reviewing Tuntun. Tuntun is a guided home-practice application for adults recovering from stroke. It demonstrates selected rehabilitation movements, provides audiovisual guidance, counts repetitions that satisfy the app's exercise rules, and records practice history for the user and caregiver.

Tuntun does **not** diagnose stroke, determine whether a person is medically safe to exercise, prescribe treatment, measure clinical range of motion, or replace a physician, occupational therapist, or physiotherapist. Camera-derived joint positions, angles, range percentages, posture reminders, and movement-quality indicators are approximate exercise-guidance values produced from monocular 2D pose observations. They are not presented as validated medical measurements.

Users are instructed to perform only exercises that have been approved for them, to work within a comfortable pain-free range, to use caregiver assistance where required, and to stop and seek professional advice if they experience pain, dizziness, chest discomfort, unusual shortness of breath, or loss of balance.

The following sections explain the clinical rationale for each movement, the session flow, and the information shown in Progress. The cited literature supports the rehabilitation principles and movement categories. It does not claim that the current Tuntun software, Apple Vision tracking implementation, thresholds, or outcomes have already been clinically validated.

---

## Exercise rationale

### 1. Thumb-to-Finger Opposition — “Sentuh Jempol ke Jari”

**Reasoning:**

This exercise practises thumb opposition, precision-pinch preparation, selective finger movement, and hand coordination. These abilities are used when manipulating small objects and completing activities of daily living. Evidence supports graded, repetitive upper-limb and hand practice after stroke. More specific finger-training studies also show that finger tracking, individuation, and multifinger coordination can improve trained dexterity components in selected stroke participants.

The papers do not prove that Tuntun's exact thumb-to-finger sequence independently restores hand function. Tuntun therefore describes it as coordination practice, not as a cure or a validated clinical assessment.

**Paper links:**

- [A self-administered Graded Repetitive Arm Supplementary Program (GRASP): multi-site randomized controlled trial](https://pubmed.ncbi.nlm.nih.gov/19359633/)
- [Comparison of finger tracking versus simple movement training via telerehabilitation after stroke](https://pubmed.ncbi.nlm.nih.gov/17351083/)
- [Training finger individuation with a mechatronic–virtual reality system after stroke](https://pubmed.ncbi.nlm.nih.gov/25542201/)
- [Interactive manual-dexterity training after stroke: pilot randomized controlled trial](https://pubmed.ncbi.nlm.nih.gov/37464404/)

### 2. Elbow Bend — “Tekuk Siku”

**Reasoning:**

Elbow flexion and extension are components of reaching, bringing the hand toward the body, and positioning the hand for functional tasks. Stroke-rehabilitation guidelines support frequently repeated, graded, task-specific upper-limb practice. Kinematic literature also uses elbow movement and movement time when describing post-stroke reaching performance.

The app does not claim that isolated elbow bending alone improves independence. It is presented as a movement component within a broader daily practice plan.

**Paper links:**

- [AHA/ASA Guidelines for Adult Stroke Rehabilitation and Recovery](https://www.ahajournals.org/doi/full/10.1161/STR.0000000000000098)
- [What Is the Evidence for Physical Therapy Poststroke? Systematic review and meta-analysis](https://pubmed.ncbi.nlm.nih.gov/24505342/)
- [Systematic Review on Kinematic Assessments of Upper Limb Movements After Stroke](https://pubmed.ncbi.nlm.nih.gov/30776997/)

### 3. Full Fist and Open Hand — “Kepal dan Buka Tangan”

**Reasoning:**

Closing and opening the hand practise grasp and release, which are required for holding and letting go of everyday objects. GRASP and other task-oriented programs support graded, repetitive arm-and-hand practice. Finger-extension evidence is also relevant to active hand opening.

This evidence supports the grasp-and-release movement category, not a claim that repeated empty-hand fist movements alone reduce spasticity or guarantee functional recovery.

**Paper links:**

- [GRASP multi-site randomized controlled trial](https://pubmed.ncbi.nlm.nih.gov/19359633/)
- [Effect of task-specific training and wrist–finger extension splint on hand function after stroke](https://pubmed.ncbi.nlm.nih.gov/28946577/)
- [Task-oriented training on dexterous hand movements after stroke](https://pubmed.ncbi.nlm.nih.gov/35881414/)
- [Reach-to-grasp coordination interventions after stroke: systematic review](https://pubmed.ncbi.nlm.nih.gov/22672598/)

### 4. Hook Fist — “Tekuk Jari Mengait”

**Reasoning:**

The hook-fist pattern asks the user to flex the finger interphalangeal joints while limiting movement at other joints. Its purpose is to practise differential finger-joint control rather than only a whole-hand grasp.

We did not find a high-quality stroke trial validating hook fist as a stand-alone intervention. Its inclusion is supported only indirectly by evidence on finger individuation, coordination, hand opening and closing, and graded hand practice. It should therefore be retained only with clinical-team approval and must not be described as an independently proven stroke treatment.

**Paper links:**

- [Training finger individuation with a mechatronic–virtual reality system after stroke](https://pubmed.ncbi.nlm.nih.gov/25542201/)
- [Pushing the Rehabilitation Boundaries: multifinger coordination training in chronic stroke](https://pubmed.ncbi.nlm.nih.gov/32845230/)
- [A technique to train finger coordination and independence after stroke](https://pubmed.ncbi.nlm.nih.gov/20370489/)
- [Reach-to-grasp coordination interventions after stroke: systematic review showing limited movement-specific evidence](https://pubmed.ncbi.nlm.nih.gov/22672598/)

### 5. Finger Spreading — “Renggangkan Jari”

**Reasoning:**

Finger spreading practises selective finger abduction and active hand opening. These are useful components of preparing the hand to contact, stabilize, and release objects. Finger-individuation and dexterity studies support training selective finger control, although they do not validate Tuntun's exact finger-spreading movement and dose.

Tuntun describes this as finger-coordination practice, not as a validated strength, tone, or spasticity treatment.

**Paper links:**

- [Training finger individuation with a mechatronic–virtual reality system after stroke](https://pubmed.ncbi.nlm.nih.gov/25542201/)
- [Interactive manual-dexterity training after stroke](https://pubmed.ncbi.nlm.nih.gov/37464404/)
- [Pushing the Rehabilitation Boundaries: hand motor impairment and finger individuation](https://pubmed.ncbi.nlm.nih.gov/32845230/)
- [GRASP randomized controlled trial](https://pubmed.ncbi.nlm.nih.gov/19359633/)

### 6. Sequential Finger Extension — “Luruskan Jari Satu per Satu”

**Reasoning:**

This exercise practises finger extension and individuation by asking the user to extend fingers in sequence. Selective finger movement is relevant to release, object manipulation, typing, buttoning, and other dexterity tasks. Trials of finger individuation and finger-tracking practice provide direct support for training this motor-control domain, although not for Tuntun's exact sequence.

Users with marked flexor spasticity or no active finger extension may be unable to perform the movement safely or meaningfully without professional adaptation.

**Paper links:**

- [Comparison of finger tracking versus simple movement training via telerehabilitation](https://pubmed.ncbi.nlm.nih.gov/17351083/)
- [Training finger individuation with a mechatronic–virtual reality system](https://pubmed.ncbi.nlm.nih.gov/25542201/)
- [Interactive manual-dexterity training: randomized controlled trial](https://pubmed.ncbi.nlm.nih.gov/37464404/)
- [Task-specific training and wrist–finger extension after stroke](https://pubmed.ncbi.nlm.nih.gov/28946577/)

### 7. Forearm Rotation — “Rotasi Lengan Bawah”

**Reasoning:**

Forearm pronation and supination orient the palm for eating, grooming, carrying objects, turning items, and placing the hand on different surfaces. Stroke guidance supports practising functional upper-limb tasks, and NICE evidence reviews include functional tasks that specifically use pronation and supination.

The app presents this as functional forearm-orientation practice. The optimal isolated repetition dose has not been established.

**Paper links:**

- [NICE Stroke rehabilitation evidence review: functional tasks involving pronation–supination](https://www.ncbi.nlm.nih.gov/books/NBK601177/)
- [AHA/ASA Guidelines for Adult Stroke Rehabilitation and Recovery](https://www.ahajournals.org/doi/full/10.1161/STR.0000000000000098)
- [Activity-Based Task-Oriented Training for Upper Extremity Recovery: systematic review](https://pubmed.ncbi.nlm.nih.gov/38393992/)

### 8. Arm Raise — “Angkat Lengan”

**Reasoning:**

Arm raising practises active shoulder elevation and the coordinated movement needed for forward or overhead reaching. Task-specific upper-limb practice is guideline-supported. A randomized trial reported additional benefits from scapulohumeral training in selected stroke participants.

Post-stroke scapular and humeral mechanics can be altered, and a painful or subluxed shoulder requires professional assessment. Tuntun instructs the user to remain within a comfortable pain-free range. It does not require the user to force the arm to a maximum height.

**Paper links:**

- [Effects of scapulo-humeral training after stroke: randomized controlled trial](https://pubmed.ncbi.nlm.nih.gov/38194359/)
- [Scapular and humeral movement patterns during range-of-motion exercises after stroke](https://pubmed.ncbi.nlm.nih.gov/21475080/)
- [AHA/ASA Guidelines for Adult Stroke Rehabilitation and Recovery](https://www.ahajournals.org/doi/full/10.1161/STR.0000000000000098)

### 9. Directional Reaching — “Jangkauan Terarah”

**Reasoning:**

Directional reaching uses goal-directed targets in several directions and requires the hand to return to its starting position between accepted repetitions. Repetitive goal-directed task practice is central to post-stroke rehabilitation. A randomized trial of seated reaching reported improvements in reach distance, movement time, affected-side loading, and some transfer to standing performance.

The paper supports the reaching principle. It does not validate Tuntun's exact bubble positions, size, hold time, or camera-acceptance algorithm.

**Paper links:**

- [Sitting training early after stroke improves sitting ability and quality](https://pubmed.ncbi.nlm.nih.gov/17535145/)
- [Home-based reach-to-grasp training after stroke: pilot randomized controlled trial](https://pubmed.ncbi.nlm.nih.gov/27470470/)
- [AHA/ASA Guidelines for Adult Stroke Rehabilitation and Recovery](https://www.ahajournals.org/doi/full/10.1161/STR.0000000000000098)

### 10. Cross-Midline Practice and Trunk Control — “Keseimbangan”

**Reasoning:**

This activity asks the active hand to cross the body midline toward the opposite shoulder while the app monitors sustained lateral trunk shift and shoulder-width changes. Post-stroke reaching commonly includes increased or earlier trunk recruitment. Research on trunk restraint indicates that limiting excessive compensatory trunk movement can alter reaching patterns and may improve impairment-related outcomes.

Tuntun's posture warning is a gentle exercise cue. It is not a diagnosis of balance impairment, and the application does not describe a user as “cheating.” Some compensatory movement may be functionally appropriate; clinician configuration and interpretation remain necessary.

**Paper links:**

- [Use of the trunk for reaching targets in adult hemiparesis](https://pubmed.ncbi.nlm.nih.gov/11880893/)
- [Task-specific training with trunk restraint on arm recovery after stroke](https://pubmed.ncbi.nlm.nih.gov/16339469/)
- [Trunk restraint to promote upper-extremity recovery: systematic review and meta-analysis](https://pubmed.ncbi.nlm.nih.gov/24515929/)
- [Trunk training exercises after stroke: systematic review](https://pubmed.ncbi.nlm.nih.gov/24018373/)

### 11. Shoulder External Rotation — “Putar Bahu ke Arah Luar”

**Reasoning:**

External rotation is used in shoulder positioning and coordinated reaching. One randomized trial found that comfortable external-rotation positioning reduced the development of external-rotation contracture in selected early post-stroke participants. Scapulohumeral training also has broader functional support.

Positioning evidence is not proof that Tuntun's active external-rotation repetitions are independently effective. The movement is therefore presented as comfortable shoulder-movement practice and must not be forced through pain.

**Paper links:**

- [Thirty minutes of positioning reduces shoulder external-rotation contracture after stroke](https://pubmed.ncbi.nlm.nih.gov/15706548/)
- [Effects of scapulo-humeral training after stroke](https://pubmed.ncbi.nlm.nih.gov/38194359/)
- [Scapular and humeral movement patterns after stroke](https://pubmed.ncbi.nlm.nih.gov/21475080/)

### 12. Shoulder Internal Rotation — “Putar Bahu ke Arah Dalam”

**Reasoning:**

Internal rotation is used in hand-to-body positioning and many self-care tasks. However, post-stroke flexor synergy can already bias the shoulder toward internal rotation. For that reason, Tuntun does not claim that isolated internal rotation is universally appropriate. It should be enabled only when approved for the user by the rehabilitation team.

The evidence is indirect and comes from broader task-specific upper-limb training, rather than a high-quality trial of isolated internal-rotation repetitions.

**Paper links:**

- [AHA/ASA Guidelines for Adult Stroke Rehabilitation and Recovery](https://www.ahajournals.org/doi/full/10.1161/STR.0000000000000098)
- [Activity-Based Task-Oriented Training for Upper Extremity Recovery](https://pubmed.ncbi.nlm.nih.gov/38393992/)
- [Scapular and humeral movement patterns after stroke](https://pubmed.ncbi.nlm.nih.gov/21475080/)

### 13. Shoulder Flexion with External Rotation — “Fleksi Bahu dengan Rotasi”

**Reasoning:**

This activity combines forward arm elevation with outward humeral rotation and palm-up orientation. Post-stroke studies report altered scapulohumeral movement and reduced humeral external rotation during elevation. Coordinated, pain-free scapulohumeral exercise is therefore clinically relevant.

The exact Tuntun combination and target are not independently validated. The application treats it as coordinated movement practice, not a clinical shoulder test.

**Paper links:**

- [Scapular and humeral movement patterns after stroke](https://pubmed.ncbi.nlm.nih.gov/21475080/)
- [Effects of scapulo-humeral training after stroke](https://pubmed.ncbi.nlm.nih.gov/38194359/)
- [Thirty minutes of positioning in external rotation after stroke](https://pubmed.ncbi.nlm.nih.gov/15706548/)

### 14. Sit-to-Stand — “Berdiri dari Posisi Duduk”

**Reasoning:**

Sit-to-stand is a functional transfer that requires lower-limb force, postural control, balance, and coordinated forward movement. A Cochrane review found evidence for improvements in sit-to-stand time and lateral symmetry. A randomized trial and a later meta-analysis also reported benefits for sit-to-stand ability, balance, functional mobility, or task duration.

Tuntun requires an appropriate stable chair and caregiver or professional supervision where the user is at risk of falling. The app does not independently assess cardiovascular safety, orthostatic intolerance, or fall risk.

**Paper links:**

- [Interventions for improving sit-to-stand ability following stroke: Cochrane review](https://pubmed.ncbi.nlm.nih.gov/24859467/)
- [Intensive sit-to-stand training after stroke: randomized trial](https://pubmed.ncbi.nlm.nih.gov/31227279/)
- [Sit-to-stand training after stroke: systematic review and meta-analysis](https://pubmed.ncbi.nlm.nih.gov/41204573/)

### 15. Towel Folding — “Melipat Handuk”

**Reasoning:**

Towel folding is a meaningful task-oriented activity combining reaching, grasp, release, sequencing, bilateral hand use, and an activity of daily living. Major guidelines recommend individualized ADL/IADL training and frequent, repeated, graded functional-task practice. A systematic review found support for activity-based task-oriented upper-limb training, including moderate support for home-based delivery.

The application does not claim that towel folding is superior to every other meaningful task. It is one practical task selected to practise the broader functional skills.

**Paper links:**

- [AHA/ASA Guidelines for Adult Stroke Rehabilitation and Recovery](https://www.ahajournals.org/doi/full/10.1161/STR.0000000000000098)
- [Activity-Based Task-Oriented Training for Upper Extremity Recovery: systematic review](https://pubmed.ncbi.nlm.nih.gov/38393992/)
- [Effectiveness of task-specific training using assistive devices and usual care](https://pubmed.ncbi.nlm.nih.gov/34788166/)

---

## Session-flow rationale

### 16. Animated Demonstration Before Practice

**Reasoning:**

The demonstration shows the intended start position, movement direction, target position, and return. Action-observation therapy has shown potential benefits for arm/hand function after stroke. Tuntun uses this evidence only to support showing a clear movement example. It does not claim that watching the animation alone produces recovery or that the animation is equivalent to a complete action-observation-therapy protocol.

**Paper links:**

- [Action observation therapy after stroke: systematic review and meta-analysis](https://pubmed.ncbi.nlm.nih.gov/30977387/)
- [Action observation for upper-limb rehabilitation after stroke: Cochrane review](https://doi.org/10.1002/14651858.CD011887.pub3)
- [Clinical relevance of action observation in upper-limb stroke rehabilitation: randomized trial](https://pubmed.ncbi.nlm.nih.gov/22235059/)

### 17. Readiness, Positioning, and Camera-Visibility Check

**Reasoning:**

The readiness stage separates setup from credited practice. It asks the user to use the correct body position and keeps required joints visible. This is primarily a safety and engineering control. It is not a medical screening and cannot determine whether exercise is clinically safe for a specific person.

**Paper links:**

- [AHA/ASA Guidelines for Adult Stroke Rehabilitation and Recovery](https://www.ahajournals.org/doi/full/10.1161/STR.0000000000000098)
- [Applications and limitations of markerless motion capture for clinical biomechanics](https://pmc.ncbi.nlm.nih.gov/articles/PMC8884063/)

### 18. Individual Start and Target Calibration

**Reasoning:**

The app records a session-specific start pose and a comfortably demonstrated target. This allows targets to be individualized and kept within the user's demonstrated ability. It follows the rehabilitation principle of grading tasks to individual capability.

Calibration is not described as maximum range of motion, medical ROM, impairment level, or diagnostic assessment. It is only a control reference for that exercise and camera setup.

**Paper links:**

- [AHA/ASA Guidelines: graded, repeated task-specific practice](https://www.ahajournals.org/doi/full/10.1161/STR.0000000000000098)
- [Motor-learning principles in upper-extremity rehabilitation](https://pmc.ncbi.nlm.nih.gov/articles/PMC3773509/)
- [Systematic Review on Kinematic Assessments After Stroke](https://pubmed.ncbi.nlm.nih.gov/30776997/)

### 19. Start–Target–Return Repetition Cycle

**Reasoning:**

Each accepted repetition requires a complete cycle rather than prolonged target occupancy. Returning to the starting position makes repetitions discrete, encourages repeated goal-directed movement, and prevents the app from counting several repetitions while the hand remains at one target.

This is an app counting rule based on task-specific repetitive practice; it is not itself a validated clinical outcome.

**Paper links:**

- [AHA/ASA Guidelines for Adult Stroke Rehabilitation and Recovery](https://www.ahajournals.org/doi/full/10.1161/STR.0000000000000098)
- [What Is the Evidence for Physical Therapy Poststroke?](https://pubmed.ncbi.nlm.nih.gov/24505342/)
- [Observation of amounts of movement practice during stroke rehabilitation](https://pubmed.ncbi.nlm.nih.gov/19801058/)

### 20. Configurable Repetitions and Sets

**Reasoning:**

Repetition is a central motor-practice variable. Research recommends recording actual repetitions or active practice time rather than relying only on scheduled therapy time. However, the optimal dose differs by impairment, recovery stage, fatigue, exercise, and individual tolerance. Tuntun therefore allows repetition and set counts to be configured instead of claiming one universal prescription.

**Paper links:**

- [Is More Better? Dose–response relationships in stroke rehabilitation](https://pubmed.ncbi.nlm.nih.gov/24867924/)
- [Observation of amounts of movement practice during stroke rehabilitation](https://pubmed.ncbi.nlm.nih.gov/19801058/)
- [Timing and Dose of Upper-Limb Motor Intervention After Stroke](https://pubmed.ncbi.nlm.nih.gov/34601901/)
- [Intensity of task-specific training after stroke: systematic review and meta-analysis](https://pubmed.ncbi.nlm.nih.gov/40576954/)

### 21. Short Rest Between Sets and Longer Transition Between Exercises

**Reasoning:**

Rest allows the user to manage fatigue, attention, pain, and movement quality. Stroke-fatigue guidance recommends individualized pacing, rest, and adjustment of session length. Tuntun's rest durations are usability settings, not a claim that one exact duration is clinically optimal.

**Paper links:**

- [National Clinical Guideline for Stroke: fatigue, pacing, and rest](https://www.strokeguideline.org/chapter/motor-recovery-and-physical-effects-of-stroke/?id=301)
- [Applying principles of motor learning and control to upper-extremity rehabilitation](https://pmc.ncbi.nlm.nih.gov/articles/PMC3773509/)

### 22. Left, Right, or Both-Side Selection

**Reasoning:**

Side selection allows the daily plan to follow the user's impairment, goals, and clinical recommendation. Bilateral upper-limb training may be useful, but studies do not show that it is always superior to dose-matched unilateral practice. Tuntun therefore does not automatically force bilateral practice or claim that both-side training is always better.

**Paper links:**

- [AHA/ASA Guidelines: bilateral upper-limb training may be useful](https://www.ahajournals.org/doi/full/10.1161/STR.0000000000000098)
- [Effectiveness and success factors of bilateral arm training after stroke](https://pmc.ncbi.nlm.nih.gov/articles/PMC9082277/)
- [Task-based bilateral arm training after stroke: systematic review and meta-analysis](https://pubmed.ncbi.nlm.nih.gov/37148628/)

### 23. Visual and Spoken Feedback

**Reasoning:**

The app provides knowledge of results, such as a completed repetition, and simple knowledge of performance, such as returning upright or returning to the start pose. Augmented feedback has potential value after stroke, but the literature does not identify one universally optimal type, frequency, or timing. Tuntun therefore uses concise feedback and does not interpret a warning as a diagnosis.

**Paper links:**

- [Nature, timing, frequency and type of augmented feedback after stroke: systematic review](https://pubmed.ncbi.nlm.nih.gov/20345249/)
- [Augmented auditory feedback for reaching after stroke](https://pubmed.ncbi.nlm.nih.gov/26314746/)

### 24. Completion Summary and Home-Practice History

**Reasoning:**

The summary shows what practice was recorded and supports self-monitoring. Home-exercise literature identifies clear instructions, logs, reminders, feedback, and review of progress as useful adherence strategies. A completed exercise means that Tuntun's configured repetition criteria were met; it does not mean that neurologic recovery has occurred.

**Paper links:**

- [Video and automated reminders versus paper home exercise after stroke](https://pubmed.ncbi.nlm.nih.gov/27920262/)
- [Home-based self-managed rehabilitation interventions after stroke](https://pmc.ncbi.nlm.nih.gov/articles/PMC9932529/)
- [Strategies to support home-based exercise adherence after stroke](https://bmjopen.bmj.com/content/12/1/e055946)
- [Assessing adherence to home physical-activity programs post-stroke](https://pubmed.ncbi.nlm.nih.gov/32787644/)

---

## Progress-data rationale

### 25. Exercises Completed / Planned

**Reasoning:**

This is a process and adherence indicator. It helps the user and caregiver understand whether the configured daily plan was started, partially completed, or completed. It is not a measurement of impairment, recovery, or treatment effectiveness.

**Paper links:**

- [Strategies to support home-based exercise adherence after stroke](https://bmjopen.bmj.com/content/12/1/e055946)
- [Assessing adherence to home physical-activity programs post-stroke](https://pubmed.ncbi.nlm.nih.gov/32787644/)
- [Home-based self-managed rehabilitation interventions after stroke](https://pmc.ncbi.nlm.nih.gov/articles/PMC9932529/)

### 26. Repetitions Completed / Goal and Number of Sets

**Reasoning:**

These values describe delivered movement-practice dose. Repetition count is more informative about actual practice than scheduled session time alone. The values are not converted into a recovery score, and the app does not claim that a larger number always produces a better outcome.

**Paper links:**

- [Is More Better? Dose–response relationships in stroke rehabilitation](https://pubmed.ncbi.nlm.nih.gov/24867924/)
- [Observation of amounts of movement practice during stroke rehabilitation](https://pubmed.ncbi.nlm.nih.gov/19801058/)
- [Intensity of task-specific training after stroke](https://pubmed.ncbi.nlm.nih.gov/40576954/)

### 27. Active Practice Time

**Reasoning:**

Tuntun records credited practice time while usable tracking evidence is available and excludes pauses, long frame gaps, and camera loss. Rehabilitation-dose research specifically identifies active therapy time or repetitions as preferable to scheduled time.

The value is labeled as tracked practice time. Camera loss may cause undercounting, so it is not presented as the complete therapeutic dose or total time the user moved.

**Paper links:**

- [Is More Better? Dose–response relationships in stroke rehabilitation](https://pubmed.ncbi.nlm.nih.gov/24867924/)
- [Repetitions, duration and intensity of upper-limb practice after stroke](https://pubmed.ncbi.nlm.nih.gov/32809895/)

### 28. Average Duration per Accepted Repetition

**Reasoning:**

Average repetition duration is a task-specific tempo indicator. Movement time is commonly used in post-stroke kinematic research and has received some clinimetric evaluation. It is affected by target distance, instructions, deliberate safety, impairment, pain, and strategy. A faster repetition is not automatically a better repetition.

**Paper links:**

- [Systematic Review on Kinematic Assessments After Stroke](https://pubmed.ncbi.nlm.nih.gov/30776997/)
- [Responsiveness of kinematic and clinical upper-limb measures after stroke](https://pubmed.ncbi.nlm.nih.gov/32156646/)

### 29. Approximate Observed Angle or Calibrated-Range Percentage

**Reasoning:**

The angle is a planar value calculated from camera-observed joint coordinates. The calibrated-range percentage compares a movement only with the start and target demonstrated during that app session. These values support exercise guidance and within-person review.

They are displayed with approximate wording and are not labeled as clinical range of motion. A monocular camera does not directly observe depth, and results can change with camera position, body rotation, loose clothing, occlusion, lighting, motion blur, and out-of-plane movement.

**Paper links:**

- [Applications and limitations of markerless motion capture for clinical biomechanics](https://pmc.ncbi.nlm.nih.gov/articles/PMC8884063/)
- [Systematic Review on Kinematic Assessments After Stroke](https://pubmed.ncbi.nlm.nih.gov/30776997/)
- [Responsiveness of kinematic and clinical measures after stroke](https://pubmed.ncbi.nlm.nih.gov/32156646/)

### 30. Daily and Weekly Practice History

**Reasoning:**

The calendar and missed/partial/completed states describe practice adherence. They help the user return to today's plan and allow the caregiver to review practice consistency. A missed day is never presented as clinical deterioration.

**Paper links:**

- [Strategies to support home-based exercise adherence after stroke](https://bmjopen.bmj.com/content/12/1/e055946)
- [Home-based self-managed rehabilitation interventions after stroke](https://pmc.ncbi.nlm.nih.gov/articles/PMC9932529/)
- [Video/reminder-supported home exercise after stroke](https://pubmed.ncbi.nlm.nih.gov/27920262/)

### 31. First, Selected Key/Hardest, and Last Repetition Replay

**Reasoning:**

Tuntun can retain a small sample of skeleton evidence and, when enabled, a privacy-filtered clip. The purpose is qualitative review of exercise form without retaining the entire session. Kinematic evidence can complement clinical review but should not replace validated clinical assessment.

The selection is only a sample and may not represent the complete session. Tuntun explains how the selected repetition is chosen and does not call one clip proof of recovery.

**Paper links:**

- [Systematic Review on Kinematic Assessments After Stroke](https://pubmed.ncbi.nlm.nih.gov/30776997/)
- [Responsiveness of kinematic and clinical measures after stroke](https://pubmed.ncbi.nlm.nih.gov/32156646/)

### 32. Trend Against the First, Previous, or One-Week-Earlier Session

**Reasoning:**

This is a within-person descriptive trend under approximately comparable task conditions. It can help the user and clinician notice direction over time. It is not a diagnosis, and Tuntun has not established a minimal detectable change or minimal clinically important difference for its camera-derived values.

Changes may be caused by recovery, learning, fatigue, pain, camera placement, calibration, target geometry, or tracking variability.

**Paper links:**

- [Impact of time on upper-limb movement quality after stroke](https://pubmed.ncbi.nlm.nih.gov/24161273/)
- [Systematic Review on Kinematic Assessments After Stroke](https://pubmed.ncbi.nlm.nih.gov/30776997/)

### 33. Within-Session Consistency and First-to-Last Performance

**Reasoning:**

Consistency describes variation among accepted repetitions. First-to-last comparison may show performance drift during one set. These indicators can also reflect warm-up, learning, attention, target variation, pain, motivation, camera error, or fatigue.

Tuntun must not label these values as a validated fatigue test or neurologic endurance score. Patient-reported fatigue and clinical assessment remain necessary.

**Paper links:**

- [Systematic Review on Kinematic Assessments After Stroke](https://pubmed.ncbi.nlm.nih.gov/30776997/)
- [National Clinical Guideline for Stroke: fatigue assessment and pacing](https://www.strokeguideline.org/chapter/motor-recovery-and-physical-effects-of-stroke/?id=301)

### 34. Cross-Midline Dwell Time and Trunk-Compensation Events

**Reasoning:**

Dwell time records how long the hand remained within the app-defined target conditions. A compensation event records a sustained posture-warning episode, not a diagnosis. Excessive trunk recruitment during post-stroke reaching is a recognized clinical phenomenon, but Tuntun's monocular thresholds and event counts have not yet been clinically validated.

These values are best treated as task/process information and clinician-review aids. The application should use supportive wording and must allow for the possibility that some compensation is functionally necessary.

**Paper links:**

- [Use of the trunk for reaching targets in adult hemiparesis](https://pubmed.ncbi.nlm.nih.gov/11880893/)
- [Task-specific training with trunk restraint after stroke](https://pubmed.ncbi.nlm.nih.gov/16339469/)
- [Trunk restraint systematic review and meta-analysis](https://pubmed.ncbi.nlm.nih.gov/24515929/)

### 35. Path Smoothness

**Reasoning:**

Movement smoothness is studied as a description of movement segmentation and coordination after stroke. However, smoothness formulas are not interchangeable, and jerk-based values can behave counterintuitively during recovery. Kinematic reviews also report limited standardization and incomplete clinimetric validation.

Tuntun therefore treats path smoothness as an exploratory clinician-facing indicator. It is not converted into a percentage of health, diagnosis, or proof of recovery.

**Paper links:**

- [Movement Smoothness Changes during Stroke Recovery](https://pmc.ncbi.nlm.nih.gov/articles/PMC6758113/)
- [Systematic Review on Kinematic Assessments After Stroke](https://pubmed.ncbi.nlm.nih.gov/30776997/)
- [Impact of time on quality of upper-limb motor control after stroke](https://pubmed.ncbi.nlm.nih.gov/24161273/)

---

## Measurement and claim limitations

### 36. Apple Vision Tracking Is Exercise Guidance, Not a Medical Measurement

**Reasoning:**

Tuntun uses monocular 2D body/hand pose observations. A single RGB camera does not directly measure depth. Results are influenced by camera angle, device distance, body rotation, occlusion, loose clothing, lighting, motion blur, overlapping limbs, tracking confidence, and movement outside the image plane.

For this reason, Tuntun uses wording such as “approximate observed angle,” “observed movement in this session,” “tracked practice time,” “posture reminder,” and “camera tracking temporarily unavailable.” Tuntun does not use “clinical ROM,” “medical-grade angle,” “balance disorder detected,” “spasticity measured,” “recovery percentage,” or “diagnosis.”

**Paper links:**

- [Applications and limitations of markerless motion capture methods](https://pmc.ncbi.nlm.nih.gov/articles/PMC8884063/)
- [Systematic Review on Kinematic Assessments After Stroke](https://pubmed.ncbi.nlm.nih.gov/30776997/)
- [Apple App Review Guidelines, Section 1.4.1](https://developer.apple.com/app-store/review/guidelines/)

### 37. Safety and Professional Oversight

**Reasoning:**

The exercise list is not a universal prescription. Exercise selection, range, support, dose, and supervision can be affected by shoulder pain or subluxation, spasticity, contracture, sensory loss, neglect, fall risk, cardiovascular status, orthostatic symptoms, fatigue, cognition, and the ability to understand instructions.

The application reminds users to follow professional advice and stop when symptoms occur. Sit-to-stand requires a stable chair and appropriate assistance. Shoulder movements must remain comfortable and pain-free. Tuntun does not independently clear a person for exercise.

**Paper links:**

- [AHA/ASA Guidelines for Adult Stroke Rehabilitation and Recovery](https://www.ahajournals.org/doi/full/10.1161/STR.0000000000000098)
- [National Clinical Guideline for Stroke](https://www.strokeguideline.org/chapter/motor-recovery-and-physical-effects-of-stroke/)
- [Scapular and humeral movement patterns after stroke](https://pubmed.ncbi.nlm.nih.gov/21475080/)
- [Apple App Review Guidelines, Section 1.4.1](https://developer.apple.com/app-store/review/guidelines/)

---

## Closing response

Tuntun's cited evidence supports the use of repeated, graded, task-specific, and functionally meaningful practice after stroke. Movement-specific evidence is strongest for sit-to-stand, goal-directed reaching, and functional task practice. Evidence for isolated finger and shoulder patterns is more limited and is presented honestly as component-level support.

The application does not claim that the cited papers clinically validate the Tuntun software. The camera algorithms, repetition rules, calibration, dwell thresholds, compensation thresholds, and exploratory kinematic indicators require separate Tuntun-specific technical and clinical validation before they can be marketed as medical measurements or treatment outcomes.

For App Review, we can provide the intended-use statement, exercise and safety instructions, calculation methodology, supported-device tests, privacy and deletion behavior, clinician review, and future Tuntun-specific validation reports.

Thank you for your review.

---

## Research method — desk research

This evidence response was prepared through our own desk research. We reviewed peer-reviewed publications and primary sources available through PubMed, PubMed Central, Cochrane, professional stroke-rehabilitation guidelines, DOI and publisher records, and Apple's official App Review documentation. We then mapped the findings to each Tuntun movement, session-flow decision, and progress indicator.

We distinguished direct, movement-specific evidence from indirect support for broader rehabilitation principles. General rehabilitation literature is not presented as clinical validation of Tuntun's camera algorithms, repetition rules, calibration, movement-quality measurements, or treatment effectiveness. Those product-specific claims require separate technical and clinical validation.
