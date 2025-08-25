-- K53 Multiple-Choice Questions Setup Script for Supabase
-- Run this SQL in your Supabase SQL editor to create the questions table and add sample data

-- Create k53_questions table to store multiple-choice questions
CREATE TABLE IF NOT EXISTS public.k53_questions (
    id SERIAL PRIMARY KEY,
    question_text TEXT NOT NULL,
    options JSONB NOT NULL, -- Stores array of choices: ["Option A", "Option B", ...]
    correct_answer INTEGER NOT NULL, -- Index of the correct option (0-based)
    category TEXT NOT NULL, -- e.g., 'Road Signs', 'Rules of the Road', 'Vehicle Controls'
    difficulty_level TEXT DEFAULT 'Medium', -- Easy, Medium, Hard
    explanation TEXT, -- Explanation for the correct answer
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Create indexes for better query performance
CREATE INDEX IF NOT EXISTS idx_k53_questions_category ON public.k53_questions(category);
CREATE INDEX IF NOT EXISTS idx_k53_questions_difficulty ON public.k53_questions(difficulty_level);

-- Insert sample K53 multiple-choice questions
INSERT INTO public.k53_questions (question_text, options, correct_answer, category, difficulty_level, explanation) VALUES
(
    'What does this sign mean?',
    '["No entry", "No stopping", "No overtaking", "No U-turn"]',
    0,
    'Road Signs',
    'Easy',
    'This sign indicates no entry for vehicles.'
),
(
    'What is the speed limit in a residential area?',
    '["30 km/h", "40 km/h", "50 km/h", "60 km/h"]',
    2,
    'Rules of the Road',
    'Easy',
    'The speed limit in a residential area is 60 km/h unless otherwise posted.'
),
(
    'When approaching a traffic light that turns yellow, you should:',
    '["Speed up to beat the red light", "Stop if it is safe to do so", "Continue at the same speed", "Sound your horn"]',
    1,
    'Rules of the Road',
    'Medium',
    'Yellow light means prepare to stop. Stop if it is safe, otherwise proceed with caution.'
),
(
    'What does a solid white line across the road indicate?',
    '["You may overtake if clear", "You must stop", "No overtaking allowed", "Pedestrian crossing"]',
    2,
    'Road Markings',
    'Medium',
    'A solid white line means no overtaking is allowed.'
),
(
    'How far must you park from a fire hydrant?',
    '["1 meter", "1.5 meters", "2 meters", "3 meters"]',
    1,
    'Parking Rules',
    'Hard',
    'You must park at least 1.5 meters away from a fire hydrant.'
),
(
    'What does a triangular road sign with a red border usually indicate?',
    '["Warning", "Mandatory action", "Information", "Prohibition"]',
    0,
    'Road Signs',
    'Easy',
    'Triangular signs with a red border are warning signs.'
),
(
    'When may you cross a solid white line in the middle of the road?',
    '["Never", "Only to avoid an obstruction", "When overtaking at night", "When there is no oncoming traffic"]',
    1,
    'Rules of the Road',
    'Medium',
    'You may cross a solid line only to avoid an obstruction, never to overtake.'
),
(
    'At a 4-way stop, who has the right of way?',
    '["The first vehicle to stop", "The vehicle on the left", "The vehicle on the right", "The largest vehicle"]',
    0,
    'Rules of the Road',
    'Medium',
    'The vehicle that stops first has the right of way at a 4-way stop.'
),
(
    'What does a flashing red traffic light mean?',
    '["Proceed with caution", "Stop and wait for green", "Stop and proceed when safe", "Yield to oncoming traffic"]',
    2,
    'Rules of the Road',
    'Medium',
    'A flashing red light means stop completely and proceed only when safe.'
),
(
    'Which foot should operate the clutch pedal in a manual vehicle?',
    '["Right foot", "Left foot", "Both feet", "Either foot"]',
    1,
    'Vehicle Controls',
    'Easy',
    'The clutch pedal must always be operated with the left foot.'
),
(
    'When are you allowed to use your hooter (horn)?',
    '["To greet someone", "When overtaking in any area", "To avoid an accident", "In a residential area at night"]',
    2,
    'Rules of the Road',
    'Easy',
    'You may only use the horn to warn other road users and prevent an accident.'
),
(
    'How close may you park to a pedestrian crossing?',
    '["Within 2 meters", "Within 5 meters", "Within 9 meters", "Within 12 meters"]',
    2,
    'Parking Rules',
    'Hard',
    'You may not park within 9 meters of a pedestrian crossing.'
),
(
    'If your vehicle''s headlights fail at night, what is the first thing you should do?',
    '["Switch on the hazard lights", "Stop immediately in the road", "Flash your brights", "Drive slower without lights"]',
    0,
    'Vehicle Controls',
    'Hard',
    'If headlights fail, use hazards and stop safely off the road.'
),
(
    'What does a yellow painted line on the side of the road mean?',
    '["No stopping during certain hours", "Bus stop only", "Taxi rank only", "Parking allowed for 1 hour"]',
    0,
    'Road Markings',
    'Medium',
    'A single yellow line indicates no stopping during restricted hours.'
),
(
    'What is the minimum following distance on a dry road?',
    '["1 second", "2 seconds", "3 seconds", "4 seconds"]',
    1,
    'General Driving',
    'Easy',
    'You must keep a 2-second following distance on dry roads, and longer if wet.'
),
(
    'What does a circular red-bordered sign indicate?',
    '["Warning", "Regulatory / You must obey", "Information", "Temporary condition"]',
    1,
    'Road Signs',
    'Easy',
    'Circular red-bordered signs are regulatory signs and must be obeyed.'
),
(
    'What does a chevron board (black arrow on yellow background) indicate?',
    '["Pedestrian crossing ahead", "Sharp change of direction", "No overtaking", "Parking area"]',
    1,
    'Road Signs',
    'Medium',
    'Chevron boards indicate a sharp change in road direction, usually at a bend.'
),
(
    'When driving downhill, which gear should you use?',
    '["Neutral", "Higher gear", "Lower gear", "Any gear"]',
    2,
    'Vehicle Controls',
    'Medium',
    'Use a lower gear when driving downhill to control speed using engine braking.'
),
(
    'What does a broken white line down the middle of the road mean?',
    '["No overtaking", "Overtaking allowed if safe", "Stop line", "Pedestrian crossing"]',
    1,
    'Road Markings',
    'Easy',
    'A broken white line means overtaking is allowed if it is safe to do so.'
),
(
    'When are you required to dim your headlights?',
    '["Only in the rain", "When following another vehicle", "When there are pedestrians", "Never"]',
    1,
    'Rules of the Road',
    'Easy',
    'You must dim your headlights when approaching or following another vehicle.'
),
(
    'What is the legal blood alcohol limit for private drivers in South Africa?',
    '["0.02g per 100ml", "0.05g per 100ml", "0.08g per 100ml", "0.10g per 100ml"]',
    1,
    'Rules of the Road',
    'Hard',
    'The limit is 0.05g per 100ml for private drivers.'
),
(
    'What should you do if you see a school bus stopped with flashing lights?',
    '["Overtake quickly", "Stop until safe to proceed", "Sound your horn", "Ignore and continue"]',
    1,
    'Rules of the Road',
    'Medium',
    'Always stop when a school bus is stopped with flashing lights until it is safe.'
),
(
    'What does a red "X" above a lane mean on an overhead signal?',
    '["Lane open", "Lane closed", "Toll gate ahead", "Keep left"]',
    1,
    'Road Signs',
    'Medium',
    'A red "X" above a lane means the lane is closed to traffic.'
),
(
    'What is the correct hand signal for turning right?',
    '["Right arm straight out", "Left arm bent upwards", "Right arm bent upwards", "Left arm straight out"]',
    0,
    'Vehicle Controls',
    'Medium',
    'Extending your right arm straight out signals a right turn.'
),
(
    'What should you do if a pedestrian is on a zebra crossing?',
    '["Stop and give way", "Hoot to warn them", "Drive slowly around them", "Ignore and continue"]',
    0,
    'Rules of the Road',
    'Easy',
    'Drivers must always stop for pedestrians at a zebra crossing.'
),
(
    'What does a red triangle with a picture of children indicate?',
    '["Playground nearby", "School zone ahead", "Pedestrian crossing", "No pedestrians allowed"]',
    1,
    'Road Signs',
    'Easy',
    'A red triangular sign with children indicates a school zone ahead.'
),
(
    'When skidding on a slippery road, you should:',
    '["Brake hard", "Steer in the direction of the skid", "Accelerate quickly", "Turn steering wheel opposite to skid"]',
    1,
    'General Driving',
    'Hard',
    'Steer in the direction of the skid to regain control of the vehicle.'
),
(
    'How close may you stop to an intersection?',
    '["Within 3 meters", "Within 5 meters", "Within 9 meters", "Within 12 meters"]',
    2,
    'Parking Rules',
    'Medium',
    'You may not stop within 9 meters of an intersection.'
),
(
    'What does a blue circular sign indicate?',
    '["Compulsory instruction", "Warning", "No entry", "Temporary restriction"]',
    0,
    'Road Signs',
    'Medium',
    'Blue circular signs give compulsory instructions (e.g., turn left only).'
),
(
    'When driving at night, when should you use your hazard lights?',
    '["When overtaking", "When parked in a dangerous spot", "When changing lanes", "When turning right"]',
    1,
    'Rules of the Road',
    'Medium',
    'Hazard lights are used to warn other drivers when your vehicle is a danger.'
),
(
    'What does a yield sign mean?',
    '["Stop completely", "Give way to other traffic", "You have right of way", "No entry"]',
    1,
    'Road Signs',
    'Easy',
    'A yield sign means you must give way to traffic on the main road.'
),
(
    'What does a red circle with a diagonal line across a horn symbol mean?',
    '["Hoot when necessary", "Hooting allowed", "No hooting", "Emergency vehicles only"]',
    2,
    'Road Signs',
    'Easy',
    'This sign indicates that hooting is not allowed in that area.'
),
(
    'When driving in fog, you should:',
    '["Use hazard lights", "Use high beam headlights", "Use fog lights or low beam headlights", "Switch off lights"]',
    2,
    'General Driving',
    'Medium',
    'Fog lights or low beams are safest in fog. High beams reflect back and reduce visibility.'
),
(
    'What does a red traffic arrow mean?',
    '["You may go straight only", "You must stop in that direction", "Yield to traffic", "Proceed with caution"]',
    1,
    'Rules of the Road',
    'Medium',
    'A red arrow means you must stop before turning in that direction.'
),
(
    'Which document must you always carry while driving?',
    '["Your ID book", "Your vehicle registration papers", "Your driver''s license", "Your proof of insurance"]',
    2,
    'Rules of the Road',
    'Easy',
    'It is legally required to carry your valid driver''s license at all times.'
),
(
    'What is the minimum tread depth allowed on vehicle tyres?',
    '["0.5 mm", "1.0 mm", "1.6 mm", "2.0 mm"]',
    2,
    'Vehicle Controls',
    'Hard',
    'Tyres must have at least 1.6 mm of tread depth across the surface.'
),
(
    'When should you NOT overtake another vehicle?',
    '["On a straight road", "At a pedestrian crossing", "When the road is clear", "On a dual carriageway"]',
    1,
    'Rules of the Road',
    'Easy',
    'You may not overtake at a pedestrian crossing.'
),
(
    'What must you do when approaching a railway crossing without barriers?',
    '["Accelerate quickly", "Hoot and proceed", "Stop, look, and proceed when safe", "Ignore if no train is visible"]',
    2,
    'Rules of the Road',
    'Medium',
    'Always stop and check carefully before crossing railway tracks.'
),
(
    'Which lane should you use on a highway if you are driving slowly?',
    '["Left lane", "Middle lane", "Right lane", "Any lane"]',
    0,
    'General Driving',
    'Easy',
    'The left lane is for slower-moving vehicles on a highway.'
),
(
    'When driving at night, how far ahead should your headlights illuminate the road?',
    '["50 meters", "100 meters", "150 meters", "200 meters"]',
    1,
    'Vehicle Controls',
    'Medium',
    'Your headlights should light up the road at least 100 meters ahead.'
),
(
    'What is the maximum speed limit on a freeway in South Africa (unless otherwise indicated)?',
    '["100 km/h", "110 km/h", "120 km/h", "130 km/h"]',
    2,
    'Rules of the Road',
    'Easy',
    'The general maximum freeway speed is 120 km/h unless posted otherwise.'
),
(
    'What does a solid yellow line next to the curb mean?',
    '["No parking at any time", "Loading zone only", "Bus lane", "Taxi rank"]',
    0,
    'Road Markings',
    'Medium',
    'A solid yellow line at the curb means no stopping or parking at any time.'
),
(
    'If your brakes fail while driving downhill, what should you do first?',
    '["Switch off the engine", "Shift to a lower gear and use the handbrake carefully", "Jump out of the vehicle", "Sound the horn continuously"]',
    1,
    'Vehicle Controls',
    'Hard',
    'Shift down to a lower gear and carefully apply the handbrake.'
),
(
    'What does a white "H" painted on the road mean?',
    '["Hospital nearby", "Helicopter landing zone", "Heavy vehicle parking", "Hazardous zone"]',
    0,
    'Road Markings',
    'Medium',
    'A white "H" indicates a nearby hospital — be cautious and reduce noise.'
),
(
    'When turning left at an intersection, which lane must you turn into?',
    '["Any available lane", "The nearest (left) lane", "The farthest lane", "The middle lane"]',
    1,
    'Rules of the Road',
    'Easy',
    'You must always turn into the nearest available lane on your side.'
),
(
    'What does a sign with a red circle and a number inside it mean?',
    '["Recommended speed", "Maximum speed limit", "Minimum speed limit", "Average speed"]',
    1,
    'Road Signs',
    'Easy',
    'This sign shows the maximum legal speed limit for that road section.'
),
(
    'How often should you check your mirrors while driving?',
    '["Every 5–10 seconds", "Only before overtaking", "Only in heavy traffic", "Every time you brake"]',
    0,
    'General Driving',
    'Medium',
    'Check mirrors every 5–10 seconds to stay aware of surrounding traffic.'
),
(
    'Which vehicle has the right of way on a narrow road with a passing place?',
    '["The smaller vehicle", "The larger vehicle", "The vehicle closer to the passing place", "The vehicle going uphill"]',
    3,
    'Rules of the Road',
    'Hard',
    'On steep or narrow roads, vehicles going uphill have the right of way.'
),
(
    'What must you do when approaching a flashing amber traffic light?',
    '["Stop completely", "Proceed with caution", "Ignore it", "Accelerate quickly"]',
    1,
    'Rules of the Road',
    'Medium',
    'A flashing amber light means proceed with caution and yield if necessary.'
),
(
    'What does a solid white line at an intersection mean?',
    '["Stop line", "Pedestrian lane", "Parking area", "No overtaking zone"]',
    0,
    'Road Markings',
    'Easy',
    'A solid white line across the road at an intersection indicates a stop line.'
),
(
    'What does a red octagonal sign with white letters mean?',
    '["Stop", "Yield", "No Entry", "Danger"]',
    0,
    'Road Signs',
    'Easy',
    'An octagonal red sign means STOP – you must come to a complete halt.'
),
(
    'What does a rectangular green road sign usually indicate?',
    '["Compulsory instruction", "Information / guidance", "Warning", "Prohibition"]',
    1,
    'Road Signs',
    'Easy',
    'Green rectangular signs give information such as directions or distances.'
),
(
    'What does a road sign with a black car and wavy lines mean?',
    '["Steep hill", "Slippery road", "Loose gravel", "Flooded area"]',
    1,
    'Road Signs',
    'Medium',
    'This sign warns of a slippery road surface.'
),
(
    'What does a red triangle with a picture of a cow mean?',
    '["No farm vehicles", "Cattle crossing ahead", "Animal market", "Farm boundary"]',
    1,
    'Road Signs',
    'Medium',
    'It warns that cattle may be crossing ahead.'
),
(
    'What does a blue sign with a white "P" mean?',
    '["Parking allowed", "Pedestrian crossing", "Police nearby", "Private area"]',
    0,
    'Road Signs',
    'Easy',
    'The letter "P" on a blue background indicates a parking area.'
),
(
    'When may you pass another vehicle on the left-hand side?',
    '["Never", "Only if the vehicle is turning right", "On a one-way road", "Both B and C"]',
    3,
    'Rules of the Road',
    'Medium',
    'You may pass on the left if the other vehicle is turning right OR on a one-way street.'
),
(
    'If you are turning right at a robot and the green arrow is lit, what must you do?',
    '["Stop first", "Turn only if no pedestrians", "Proceed in the arrow direction", "Wait for the red light to go off"]',
    2,
    'Rules of the Road',
    'Easy',
    'A green arrow gives you right of way in that direction.'
),
(
    'Who has right of way at a roundabout?',
    '["Vehicles entering", "Vehicles already in the circle", "The largest vehicle", "Pedestrians only"]',
    1,
    'Rules of the Road',
    'Easy',
    'Traffic inside the roundabout has right of way.'
),
(
    'What should you do when being overtaken by another vehicle?',
    '["Increase your speed", "Move closer to the center line", "Keep left and do not accelerate", "Sound your horn"]',
    2,
    'Rules of the Road',
    'Medium',
    'You must keep left and avoid accelerating while being overtaken.'
),
(
    'When must you switch on your vehicle''s headlights?',
    '["Only at night", "When visibility is poor", "From sunset to sunrise and in poor visibility", "Only on freeways"]',
    2,
    'Rules of the Road',
    'Easy',
    'Headlights must be used from sunset to sunrise and whenever visibility is poor.'
),
(
    'What is the function of the vehicle''s differential?',
    '["To change gears", "To apply the brakes", "To allow wheels to rotate at different speeds", "To increase fuel efficiency"]',
    2,
    'Vehicle Controls',
    'Hard',
    'The differential lets wheels rotate at different speeds when turning.'
),
(
    'Which side of the vehicle is the fuel filler cap usually indicated?',
    '["Left side", "Right side", "Shown by an arrow on the fuel gauge", "Always on the driver''s side"]',
    2,
    'Vehicle Controls',
    'Easy',
    'Most cars show an arrow on the fuel gauge to indicate filler cap side.'
),
(
    'What does the ABS system in a vehicle do?',
    '["Prevents wheels from locking during braking", "Assists in fuel saving", "Controls steering automatically", "Improves acceleration"]',
    0,
    'Vehicle Controls',
    'Medium',
    'ABS prevents the wheels from locking and helps maintain steering control during braking.'
),
(
    'When should you use your vehicle''s hazard warning lights?',
    '["When parking illegally", "When your vehicle is a temporary danger", "When overtaking", "When stopping at a stop sign"]',
    1,
    'Vehicle Controls',
    'Medium',
    'Hazard lights should only be used to warn others when your vehicle is a danger.'
),
(
    'What is the correct hand signal for slowing down or stopping?',
    '["Left arm extended downward", "Right arm extended upward", "Left arm extended outward", "Right arm waving"]',
    0,
    'Vehicle Controls',
    'Medium',
    'Extending the left arm downward indicates slowing down or stopping.'
),
(
    'When parking your car facing uphill without a kerb, you should:',
    '["Turn wheels left", "Turn wheels right", "Leave wheels straight", "Always use the handbrake only"]',
    1,
    'Parking Rules',
    'Medium',
    'When uphill without a kerb, turn wheels right so the car rolls off the road if brakes fail.'
),
(
    'How close may you park to a fire station driveway?',
    '["Within 2 meters", "Within 5 meters", "Within 9 meters", "Within 12 meters"]',
    2,
    'Parking Rules',
    'Hard',
    'You must not park within 9 meters of a fire station entrance.'
),
(
    'Which of the following is NOT a safe parking practice?',
    '["Apply the handbrake", "Leave vehicle in gear (manual)", "Leave vehicle in neutral without brake", "Switch off the ignition"]',
    2,
    'Parking Rules',
    'Easy',
    'Leaving a vehicle in neutral without brake is unsafe.'
),
(
    'You must not park within how many meters of a pedestrian crossing?',
    '["3 meters", "5 meters", "9 meters", "12 meters"]',
    2,
    'Parking Rules',
    'Medium',
    'You may not park within 9 meters of a pedestrian crossing.'
),
(
    'Where is parking specifically prohibited?',
    '["On the left side of the road", "On a hill", "On a freeway", "Near a service station"]',
    2,
    'Parking Rules',
    'Easy',
    'Parking is not allowed on freeways unless in emergencies.'
),
(
    'How should you react if a tyre bursts while driving?',
    '["Brake immediately", "Grip steering firmly and slow down gradually", "Accelerate to maintain balance", "Turn sharply to the left"]',
    1,
    'General Driving',
    'Hard',
    'Hold the steering wheel firmly and slow down gradually when a tyre bursts.'
),
(
    'What is the safest way to enter a freeway?',
    '["Stop before merging", "Accelerate in the acceleration lane to match traffic speed", "Enter slowly and carefully", "Sound your horn"]',
    1,
    'General Driving',
    'Medium',
    'Use the acceleration lane to match freeway speed and merge safely.'
),
(
    'When driving long distances, how often should you take a rest break?',
    '["Every 1 hour", "Every 2 hours", "Every 3 hours", "Only when tired"]',
    1,
    'General Driving',
    'Easy',
    'It''s recommended to take a break at least every 2 hours on long trips.'
),
(
    'When driving in heavy rain, what should you do?',
    '["Use high beams", "Reduce speed and increase following distance", "Switch off headlights", "Drive as normal"]',
    1,
    'General Driving',
    'Easy',
    'Reduce speed, increase following distance, and use low beams in heavy rain.'
),
(
    'What is the correct action when an emergency vehicle approaches with sirens?',
    '["Maintain your speed", "Pull over to the left and stop", "Stop in the middle of the road", "Accelerate to get away"]',
    1,
    'General Driving',
    'Easy',
    'Always pull over to the left and stop for emergency vehicles.'
);

-- Add comments to the table
COMMENT ON TABLE public.k53_questions IS 'Stores K53 driver''s license multiple-choice questions';
COMMENT ON COLUMN public.k53_questions.options IS 'JSON array of answer options';
COMMENT ON COLUMN public.k53_questions.correct_answer IS 'Index of the correct option (0-based)';

-- Query to fetch random questions for a quiz (example)
-- SELECT * FROM public.k53_questions ORDER BY RANDOM() LIMIT 10;