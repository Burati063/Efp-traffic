-- Authoritative seed data for the Federal Traffic Penalty Schedule and Annex B.
-- Fine amounts are editable defaults and MUST be validated by the Federal
-- Traffic Police before production use.

insert into public.penalty_categories
  (id, category_number, name_en, name_am, default_amount, min_amount, max_amount, is_grave)
values
  ('10000000-0000-0000-0000-000000000001', 1, '1st Category', '1ኛ ምድብ', 100, 0, 200, false),
  ('10000000-0000-0000-0000-000000000002', 2, '2nd Category', '2ኛ ምድብ', 150, 0, 300, false),
  ('10000000-0000-0000-0000-000000000003', 3, '3rd Category', '3ኛ ምድብ', 200, 0, 400, false),
  ('10000000-0000-0000-0000-000000000004', 4, '4th Category', '4ኛ ምድብ', 250, 0, 500, false),
  ('10000000-0000-0000-0000-000000000005', 5, '5th Category', '5ኛ ምድብ', 300, 0, 600, false),
  ('10000000-0000-0000-0000-000000000006', 6, '6th Category', '6ኛ ምድብ', 500, 0, 1000, true);

insert into public.penalty_offences
  (category_id, offence_code, name_en, name_am, default_amount, is_annex_b, sort_order)
values
  -- Category 1
  ('10000000-0000-0000-0000-000000000001', 'C1-01', 'Improperly hauled a vehicle.', 'ተሽከርካሪን በአግባቡ ያልጎተተ።', 100, false, 1),
  ('10000000-0000-0000-0000-000000000001', 'C1-02', 'Driving an animal on a road.', 'በመንገድ ላይ እንስሳ መርቷል።', 100, false, 2),
  ('10000000-0000-0000-0000-000000000001', 'C1-03', 'Drove vehicle without normal load supporters.', 'ተሽከርካሪን ያለመደበኛ የጭነት ደጋፊዎች አሽከርክሯል።', 100, false, 3),
  ('10000000-0000-0000-0000-000000000001', 'C1-04', 'Improperly honked the siren of a vehicle or in an inappropriate place.', 'የተሽከርካሪ ጠርሙዝ በአግባቡ ወይም ባልተገባ ቦታ አሰምቷል።', 100, false, 4),
  ('10000000-0000-0000-0000-000000000001', 'C1-05', 'Improperly honked siren.', 'ጠርሙዝን በአግባቡ አልተጠቀመም።', 100, false, 5),
  ('10000000-0000-0000-0000-000000000001', 'C1-06', 'Did not put marks upon extra load.', 'በተጨማሪ ጭነት ላይ ምልክት አላደረገም።', 100, false, 6),
  ('10000000-0000-0000-0000-000000000001', 'C1-07', 'Drove a vehicle emitting excessive smoke.', 'ከመጠን በላይ ጭስ የሚያወጣ ተሽከርካሪ አሽከርክሯል።', 100, false, 7),
  ('10000000-0000-0000-0000-000000000001', 'C1-08', 'Trained vehicle driving without a learner notice affixed.', 'የተማሪ ምልክት ሳያያዝ በማሰልጠኛ ተሽከርካሪ አሽከርክሯል።', 100, false, 8),
  ('10000000-0000-0000-0000-000000000001', 'C1-09', 'Trained vehicle driving in a non-designated place.', 'በተመደበ ቦታ ውጭ በማሰልጠኛ ተሽከርካሪ አሽከርክሯል።', 100, false, 9),
  ('10000000-0000-0000-0000-000000000001', 'C1-10', 'Trained vehicle driving at a non-designated time.', 'በተመደበ ሰዓት ውጭ በማሰልጠኛ ተሽከርካሪ አሽከርክሯል።', 100, false, 10),
  ('10000000-0000-0000-0000-000000000001', 'C1-11', 'Pitched a tent during a funeral ceremony without police permission, or failed to notify the nearest police station immediately after pitching.', 'በቀብር ሥነ ሥርዓት ወቅት ያለፖሊስ ፈቃድ ድንኳን ተክሏል፤ ወይም ከተከለ በኋላ ለአቅራቢያው ፖሊስ ጣቢያ ወዲያውኑ አልጠቀሰም።', 100, false, 11),
  ('10000000-0000-0000-0000-000000000001', 'C1-12', 'Caused a vehicle to be washed on a road.', 'በመንገድ ላይ ተሽከርካሪ እንዲታጠብ አድርጓል።', 100, false, 12),

  -- Category 2
  ('10000000-0000-0000-0000-000000000002', 'C2-01', 'Showed a sign to a direction where he does not travel.', 'ወደማይሄድበት አቅጣጫ ምልክት አሳይቷል።', 150, false, 1),
  ('10000000-0000-0000-0000-000000000002', 'C2-02', 'Parked or operated a vehicle without showing a sign.', 'ምልክት ሳያሳይ ተሽከርካሪ አቁሟል ወይም አሽከርክሯል።', 150, false, 2),
  ('10000000-0000-0000-0000-000000000002', 'C2-03', 'Carried someone on the outside part of a vehicle body.', 'በተሽከርካሪ አካል ውጫዊ ክፍል ላይ ሰው አሳጥሯል።', 150, false, 3),
  ('10000000-0000-0000-0000-000000000002', 'C2-04', 'Deviated from the direction arrow.', 'ከአቅጣጫ ቀስት ወጥቷል።', 150, false, 4),
  ('10000000-0000-0000-0000-000000000002', 'C2-05', 'Drove slowly without following the right side of a road.', 'የመንገዱን ቀኝ ጎን ሳይከተል ቀስ ብሎ አሽከርክሯል።', 150, false, 5),
  ('10000000-0000-0000-0000-000000000002', 'C2-06', 'Wrongly reversed a vehicle.', 'ተሽከርካሪን በተሳሳተ መንገድ ወደኋላ አሽከርክሯል።', 150, false, 6),
  ('10000000-0000-0000-0000-000000000002', 'C2-07', 'Did not cede priority to an overtaking vehicle.', 'ለሚቀድም ተሽከርካሪ ቅድሚያ አልሰጠም።', 150, false, 7),
  ('10000000-0000-0000-0000-000000000002', 'C2-08', 'Parked a vehicle in a forbidden place.', 'ተሽከርካሪን በተከለከለ ቦታ አቁሟል።', 150, false, 8),
  ('10000000-0000-0000-0000-000000000002', 'C2-09', 'Parked a vehicle on a traffic island.', 'ተሽከርካሪን በትራፊክ ደሴት ላይ አቁሟል።', 150, false, 9),
  ('10000000-0000-0000-0000-000000000002', 'C2-10', 'Parked a vehicle on a bridge.', 'ተሽከርካሪን በድልድይ ላይ አቁሟል።', 150, false, 10),
  ('10000000-0000-0000-0000-000000000002', 'C2-11', 'Parked a vehicle near a traffic sign.', 'ተሽከርካሪን በትራፊክ ምልክት አጠገብ አቁሟል።', 150, false, 11),
  ('10000000-0000-0000-0000-000000000002', 'C2-12', 'Parked a vehicle near a traffic light.', 'ተሽከርካሪን በትራፊክ መብራት አጠገብ አቁሟል።', 150, false, 12),
  ('10000000-0000-0000-0000-000000000002', 'C2-13', 'Did not take proper care near a railway.', 'በባቡር መንገድ አጠገብ ተገቢ ጥንቃቄ አላደረገም።', 150, false, 13),
  ('10000000-0000-0000-0000-000000000002', 'C2-14', 'Drove a vehicle without beaming during lighting time while having light.', 'መብራት እያለው በመብራት ጊዜ መብራቱን ሳያበራ አሽከርክሯል።', 150, false, 14),
  ('10000000-0000-0000-0000-000000000002', 'C2-15', 'Used a traffic road sign without legal authorization.', 'የትራፊክ መንገድ ምልክትን ያለሕጋዊ ፈቃድ ተጠቅሟል።', 150, false, 15),
  ('10000000-0000-0000-0000-000000000002', 'C2-16', 'Drove a vehicle without carrying a driving licence.', 'የመንዳት ፈቃድ ሳይይዝ ተሽከርካሪ አሽከርክሯል።', 150, false, 16),
  ('10000000-0000-0000-0000-000000000002', 'C2-17', 'Did not renew a driving licence timely.', 'የመንዳት ፈቃዱን በወቅቱ አልታደሰም።', 150, false, 17),
  ('10000000-0000-0000-0000-000000000002', 'C2-18', 'Trained vehicle driving without a permit.', 'ያለፈቃድ በማሰልጠኛ ተሽከርካሪ አሽከርክሯል።', 150, false, 18),
  ('10000000-0000-0000-0000-000000000002', 'C2-19', 'Drove a vehicle whose number plate was erased, cut off, or covered.', 'ቁጥር ታሽጎ፣ ተቆራርጦ ወይም ተሸፍኖ ያለውን ተሽከርካሪ አሽከርክሯል።', 150, false, 19),

  -- Category 3
  ('10000000-0000-0000-0000-000000000003', 'C3-01', 'Changed direction without showing a sign from 15 metres.', 'ከ15 ሜትር ርቀት ምልክት ሳያሳይ አቅጣጫ ቀይሯል።', 200, false, 1),
  ('10000000-0000-0000-0000-000000000003', 'C3-02', 'Violated a forbidding sign.', 'የእገዳ ምልክትን ጥሷል።', 200, false, 2),
  ('10000000-0000-0000-0000-000000000003', 'C3-03', 'Violated a binding sign.', 'የግዴታ ምልክትን ጥሷል።', 200, false, 3),
  ('10000000-0000-0000-0000-000000000003', 'C3-04', 'Crossed a traffic island by the left side.', 'የትራፊክ ደሴትን በግራ በኩል ተሻግሯል።', 200, false, 4),
  ('10000000-0000-0000-0000-000000000003', 'C3-05', 'Stopped on a narrow road.', 'በጠባብ መንገድ ላይ አቁሟል።', 200, false, 5),
  ('10000000-0000-0000-0000-000000000003', 'C3-06', 'Stopped on a turning point of a road.', 'በመንገድ መታጠፊያ ቦታ ላይ አቁሟል።', 200, false, 6),
  ('10000000-0000-0000-0000-000000000003', 'C3-07', 'Crossed a traffic island or a line dividing a road.', 'የትራፊክ ደሴትን ወይም መንገድ የሚከፍለውን መስመር ተሻግሯል።', 200, false, 7),
  ('10000000-0000-0000-0000-000000000003', 'C3-08', 'Rode a motor bicycle without a helmet.', 'ሞተር ብስክሌት ያለራስ ቆብ ነድቷል።', 200, false, 8),
  ('10000000-0000-0000-0000-000000000003', 'C3-09', 'Repaired a defective vehicle on a road.', 'የተበላሸ ተሽከርካሪን በመንገድ ላይ ጠግኗል።', 200, false, 9),
  ('10000000-0000-0000-0000-000000000003', 'C3-10', 'Loaded more than the determined capacity or seats.', 'ከተወሰነው አቅም ወይም መቀመጫ በላይ ጭኖበታል።', 200, false, 10),
  ('10000000-0000-0000-0000-000000000003', 'C3-11', 'Did not properly fasten or cover the load.', 'ጭነቱን በአግባቡ አላስሮትም ወይም አልሸፈነውም።', 200, false, 11),
  ('10000000-0000-0000-0000-000000000003', 'C3-12', 'Affixed curtains/plastics that prevent visibility.', 'እይታን የሚከለክሉ መጋረጃዎችን/ፕላስቲኮችን አጠግቧል።', 200, false, 12),
  ('10000000-0000-0000-0000-000000000003', 'C3-13', 'Unloaded soil, sand, stone, or similar on a non-permitted place.', 'አፈር፣ አሸዋ፣ ድንጋይ ወይም ተመሳሳይ ነገር በተፈቀደ ቦታ ውጭ አራግፏል።', 200, false, 13),
  ('10000000-0000-0000-0000-000000000003', 'C3-14', 'Committed other acts obstructing traffic flow.', 'የትራፊክ ፍሰትን የሚያውክ ሌላ ተግባር ፈጽሟል።', 200, false, 14),
  ('10000000-0000-0000-0000-000000000003', 'C3-15', 'Added an inappropriate part to a vehicle.', 'ተሽከርካሪ ላይ የማይገባ ክፍል አክሏል።', 200, false, 15),
  ('10000000-0000-0000-0000-000000000003', 'C3-16', 'Did not affix a yearly technical inspection sticker.', 'የዓመታዊ ቴክኒካዊ ምርመራ ስቲከር አልለጠፈም።', 200, false, 16),

  -- Category 4
  ('10000000-0000-0000-0000-000000000004', 'C4-01', 'Boarded or alighted a passenger while the vehicle is in motion.', 'ተሽከርካሪው እየተንቀሳቀሰ ሳለ ተሳፋሪ አስገብቷል ወይም አውርዷል።', 250, false, 1),
  ('10000000-0000-0000-0000-000000000004', 'C4-02', 'Parked on a point of entrance or exit of a vehicle.', 'በመግቢያ ወይም መውጫ ቦታ ላይ አቁሟል።', 250, false, 2),
  ('10000000-0000-0000-0000-000000000004', 'C4-03', 'Did not cause the vehicle to be inspected.', 'ተሽከርካሪው እንዲመረመር አላደረገም።', 250, false, 3),
  ('10000000-0000-0000-0000-000000000004', 'C4-04', 'Drove a vehicle with a conspicuous defect.', 'በግልጽ የሚታይ ብልሽት ያለበትን ተሽከርካሪ አሽከርክሯል።', 250, false, 4),
  ('10000000-0000-0000-0000-000000000004', 'C4-05', 'Drove a vehicle with incomplete beam.', 'ያልተሟላ የመብራት ብርሃን ባለው ተሽከርካሪ አሽከርክሯል።', 250, false, 5),
  ('10000000-0000-0000-0000-000000000004', 'C4-06', 'Stopped a vehicle alongside another vehicle.', 'ተሽከርካሪን ከሌላ ተሽከርካሪ ጎን አቁሟል።', 250, false, 6),
  ('10000000-0000-0000-0000-000000000004', 'C4-07', 'Drove a vehicle without following the direction of the turnaround.', 'የመዞሪያውን አቅጣጫ ሳይከተል አሽከርክሯል።', 250, false, 7),
  ('10000000-0000-0000-0000-000000000004', 'C4-08', 'Drove a vehicle on a traffic island.', 'በትራፊክ ደሴት ላይ ተሽከርካሪ አሽከርክሯል።', 250, false, 8),
  ('10000000-0000-0000-0000-000000000004', 'C4-09', 'Used a powerful or excessive light within the city.', 'በከተማ ውስጥ ኃይለኛ ወይም ከመጠን በላይ መብራት ተጠቅሟል።', 250, false, 9),
  ('10000000-0000-0000-0000-000000000004', 'C4-10', 'Stopped a defective vehicle on a road without a reflector.', 'የተበላሸ ተሽከርካሪን ያለአንጸባራቂ በመንገድ ላይ አቁሟል።', 250, false, 10),
  ('10000000-0000-0000-0000-000000000004', 'C4-11', 'Stopped a heavy vehicle for more than two hours.', 'ከባድ ተሽከርካሪን ከሁለት ሰዓት በላይ አቁሟል።', 250, false, 11),
  ('10000000-0000-0000-0000-000000000004', 'C4-12', 'Drove on a road a special chained vehicle travelling less than 10 km/h.', 'ከ10 ኪ.ሜ በሰዓት በታች የሚጓዝ ልዩ ሰንሰለት ያለው ተሽከርካሪ በመንገድ ላይ አሽከርክሯል።', 250, false, 12),
  ('10000000-0000-0000-0000-000000000004', 'C4-13', 'Stopped another vehicle on a bus stop.', 'በአውቶቡስ ማቆሚያ ላይ ሌላ ተሽከርካሪ አቁሟል።', 250, false, 13),

  -- Category 5
  ('10000000-0000-0000-0000-000000000005', 'C5-01', 'Drove a vehicle without a corresponding grade of driving licence.', 'ከሚያስፈልገው ደረጃ ጋር የማይመጣጠን የመንዳት ፈቃድ ይዞ ተሽከርካሪ አሽከርክሯል።', 300, false, 1),
  ('10000000-0000-0000-0000-000000000005', 'C5-02', 'Did not cede priority to another at a crossroad.', 'በመስቀለኛ መንገድ ለሌላ ቅድሚያ አልሰጠም።', 300, false, 2),
  ('10000000-0000-0000-0000-000000000005', 'C5-03', 'Did not cede priority when required.', 'ቅድሚያ መስጠት በሚገባበት ጊዜ አልሰጠም።', 300, false, 3),
  ('10000000-0000-0000-0000-000000000005', 'C5-04', 'Blocked a vehicle that a traffic light let turn right.', 'የትራፊክ መብራት ወደቀኝ እንዲዞር የፈቀደለትን ተሽከርካሪ አግዷል።', 300, false, 4),
  ('10000000-0000-0000-0000-000000000005', 'C5-05', 'Improperly overtook a vehicle.', 'ተሽከርካሪን በአግባቡ አልቀደመም።', 300, false, 5),
  ('10000000-0000-0000-0000-000000000005', 'C5-06', 'Drove a vehicle while the door is open.', 'በሩ ክፍት ሆኖ ተሽከርካሪ አሽከርክሯል።', 300, false, 6),
  ('10000000-0000-0000-0000-000000000005', 'C5-07', 'Carried a load exceeding the legally determined height, length, and width.', 'ከሕግ በላይ ቁመት፣ ርዝመት እና ስፋት ያለው ጭነት ጭኗል።', 300, false, 7),
  ('10000000-0000-0000-0000-000000000005', 'C5-08', 'Without a permit, blocked, fenced, or caused another to fence a pedestrian road.', 'ያለፈቃድ የእግረኛ መንገድን አግዷል፣ አጥሯል ወይም እንዲጠረም አድርጓል።', 300, false, 8),
  ('10000000-0000-0000-0000-000000000005', 'C5-09', 'Used a pedestrian road for a different service.', 'የእግረኛ መንገድን ለሌላ አገልግሎት ተጠቅሟል።', 300, false, 9),
  ('10000000-0000-0000-0000-000000000005', 'C5-10', 'Without police permit, pitched a tent except during a funeral ceremony.', 'ከቀብር ሥነ ሥርዓት ውጪ ያለፖሊስ ፈቃድ ድንኳን ተክሏል።', 300, false, 10),
  ('10000000-0000-0000-0000-000000000005', 'C5-11', 'Disobeyed the order of a policeman.', 'የፖሊስ ትዕዛዝ አልተቀበለም።', 300, false, 11),

  -- Category 6 (grave / very grave by default)
  ('10000000-0000-0000-0000-000000000006', 'C6-01', 'Drove while drunk or having taken drugs or chat.', 'ሰክሮ ወይም አደንዛዥ እጽ ወይም ጫት ተጠቅሞ ተሽከርካሪ አሽከርክሯል።', 500, true, 1),
  ('10000000-0000-0000-0000-000000000006', 'C6-02', 'Drove without having a driving licence.', 'የመንዳት ፈቃድ ሳይኖረው ተሽከርካሪ አሽከርክሯል።', 500, true, 2),
  ('10000000-0000-0000-0000-000000000006', 'C6-03', 'Handed over a vehicle to a person without a driving licence.', 'የመንዳት ፈቃድ ለሌለው ሰው ተሽከርካሪ አስረክቧል።', 500, true, 3),
  ('10000000-0000-0000-0000-000000000006', 'C6-04', 'Did not cede priority to a pedestrian.', 'ለእግረኛ ቅድሚያ አልሰጠም።', 500, true, 4),
  ('10000000-0000-0000-0000-000000000006', 'C6-05', 'Violated a red traffic light.', 'ቀይ የትራፊክ መብራትን ጥሷል።', 500, true, 5),
  ('10000000-0000-0000-0000-000000000006', 'C6-06', 'Drove exceeding the legally determined speed.', 'ከሕግ በላይ ፍጥነት አሽከርክሯል።', 500, true, 6),
  ('10000000-0000-0000-0000-000000000006', 'C6-07', 'Stopped where a Fire Brigade vehicle fills water.', 'የእሳት አደጋ መከላከያ ተሽከርካሪ ውሃ በሚሞላበት ቦታ አቁሟል።', 500, true, 7),
  ('10000000-0000-0000-0000-000000000006', 'C6-08', 'Did not cede priority to an emergency vehicle.', 'ለአደጋ ጊዜ ተሽከርካሪ ቅድሚያ አልሰጠም።', 500, true, 8),
  ('10000000-0000-0000-0000-000000000006', 'C6-09', 'Stopped at the gate of a Fire Brigade Station or a hospital.', 'በእሳት አደጋ መከላከያ ጣቢያ ወይም ሆስፒታል በር ላይ አቁሟል።', 500, true, 9),
  ('10000000-0000-0000-0000-000000000006', 'C6-10', 'Stopped on a pedestrian road.', 'በእግረኛ መንገድ ላይ አቁሟል።', 500, true, 10),
  ('10000000-0000-0000-0000-000000000006', 'C6-11', 'Stopped on a pedestrian crossing.', 'በእግረኛ መሻገሪያ ላይ አቁሟል።', 500, true, 11),
  ('10000000-0000-0000-0000-000000000006', 'C6-12', 'Drove without any light.', 'ያለምንም መብራት አሽከርክሯል።', 500, true, 12),
  ('10000000-0000-0000-0000-000000000006', 'C6-13', 'Drove on a forbidden road or in a forbidden direction.', 'በተከለከለ መንገድ ወይም አቅጣጫ አሽከርክሯል።', 500, true, 13),
  ('10000000-0000-0000-0000-000000000006', 'C6-14', 'Boarded or alighted a passenger or load in the middle of a road.', 'በመንገድ መሃል ተሳፋሪ ወይም ጭነት አስገብቷል/አውርዷል።', 500, true, 14),
  ('10000000-0000-0000-0000-000000000006', 'C6-15', 'Did not stop where a traffic accident was committed.', 'የትራፊክ አደጋ በተፈጸመበት ቦታ አልቆመም።', 500, true, 15);

-- Annex B rules
insert into public.annex_b_rules
  (driver_type, offence_scope, offence_count_threshold, action, duration_months, description_en, description_am)
values
  -- Private vehicle driver: grave offence more than two times
  ('private', 'grave', 3, 'suspend', 3, 'Suspend driving licence for 3 months.', 'የመንዳት ፈቃድ ለ3 ወር ይታገዳል።'),
  ('private', 'grave', 4, 'suspend', 6, 'Suspend driving licence for 6 months.', 'የመንዳት ፈቃድ ለ6 ወር ይታገዳል።'),
  ('private', 'grave', 5, 'suspend', 12, 'Suspend driving licence for 1 year.', 'የመንዳት ፈቃድ ለ1 ዓመት ይታገዳል።'),
  ('private', 'grave', 6, 'suspend', 24, 'Suspend driving licence for 2 years.', 'የመንዳት ፈቃድ ለ2 ዓመት ይታገዳል።'),
  ('private', 'grave', 7, 'revoke', 36, 'Revoke licence; a new licence may be issued after 3 years.', 'ፈቃዱ ይሰረዛል፤ ከ3 ዓመት በኋላ አዲስ ፈቃድ ሊሰጥ ይችላል።'),

  -- Private vehicle driver: traffic offences more than five times
  ('private', 'any', 6, 'reexamine_rules', 0, 'Retake the traffic rules re-examination.', 'የትራፊክ ሕግ ድጋሚ ፈተና ይወስዳል።'),
  ('private', 'any', 7, 'reexamine_practical', 0, 'Retake the practical driving demonstration examination in town.', 'በከተማ ውስጥ የተግባር መንዳት ማሳያ ፈተና ድጋሚ ይወስዳል።'),
  ('private', 'any', 8, 'reexamine_practical', 0, 'Retake the practical driving demonstration examination in town.', 'በከተማ ውስጥ የተግባር መንዳት ማሳያ ፈተና ድጋሚ ይወስዳል።'),
  ('private', 'any', 9, 'revoke', 6, 'Revoke licence; a new licence may be issued after 6 months.', 'ፈቃዱ ይሰረዛል፤ ከ6 ወር በኋላ አዲስ ፈቃድ ሊሰጥ ይችላል።'),

  -- Driver of any other vehicle: grave/very grave offence more than three times
  ('other', 'grave', 4, 'suspend', 6, 'Suspend driving licence for 6 months.', 'የመንዳት ፈቃድ ለ6 ወር ይታገዳል።'),
  ('other', 'grave', 5, 'suspend', 12, 'Suspend driving licence for 1 year.', 'የመንዳት ፈቃድ ለ1 ዓመት ይታገዳል።'),
  ('other', 'grave', 6, 'suspend', 24, 'Suspend driving licence for 2 years.', 'የመንዳት ፈቃድ ለ2 ዓመት ይታገዳል።'),
  ('other', 'grave', 7, 'revoke', 60, 'Revoke licence; a new licence may be issued after 5 years.', 'ፈቃዱ ይሰረዛል፤ ከ5 ዓመት በኋላ አዲስ ፈቃድ ሊሰጥ ይችላል።'),
  ('other', 'grave', 8, 'cancel', 0, 'Cancel the driving licence.', 'የመንዳት ፈቃዱ በሙሉ ይሰረዛል።'),

  -- Driver of any other vehicle: traffic offences more than seven times
  ('other', 'any', 8, 'reexamine_rules', 0, 'Retake the traffic rules examination.', 'የትራፊክ ሕግ ፈተና ድጋሚ ይወስዳል።'),
  ('other', 'any', 9, 'reexamine_obstacles', 0, 'Retake the obstacles examination.', 'የእንቅፋት ፈተና ድጋሚ ይወስዳል።'),
  ('other', 'any', 10, 'reexamine_practical', 0, 'Retake the practical driving demonstration examination in town.', 'በከተማ ውስጥ የተግባር መንዳት ማሳያ ፈተና ድጋሚ ይወስዳል።'),
  ('other', 'any', 11, 'revoke', 12, 'Revoke licence; a new licence may be issued after 1 year.', 'ፈቃዱ ይሰረዛል፤ ከ1 ዓመት በኋላ አዲስ ፈቃድ ሊሰጥ ይችላል።');

-- Demo drivers used by the pilot scripts and manual testing.
insert into public.drivers (id, licence_number, full_name, phone, licence_level, vehicle_type)
values
  ('20000000-0000-0000-0000-000000000001', 'AA-100001', 'Abebe Kebede', '+251911000101', 'Automobile - Level 3', 'private'),
  ('20000000-0000-0000-0000-000000000002', 'AA-100002', 'Hanna Tesfaye', '+251911000102', 'Automobile - Level 2', 'private'),
  ('20000000-0000-0000-0000-000000000003', 'OR-200003', 'Dawit Mekonnen', '+251911000103', 'Truck - Level 5', 'other')
on conflict (licence_number) do nothing;
