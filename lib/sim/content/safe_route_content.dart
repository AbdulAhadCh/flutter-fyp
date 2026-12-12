import 'package:flutter/material.dart';

import '../../models/story.dart';
import '../sim_models.dart';

const _freeActions = <SimAction>[
  SimAction(
    id: 'stepBack',
    label: LocalText('Step back', 'پیچھے ہٹیں'),
    icon: Icons.keyboard_double_arrow_left_rounded,
    cooldown: 1.2,
    effect: SimEffect(distance: 1.5, pressure: -3, brave: 2),
  ),
  SimAction(
    id: 'sayNo',
    label: LocalText(
      'Say "I don\'t know you"',
      'کہیں "میں آپ کو نہیں جانتا/جانتی"',
    ),
    icon: Icons.record_voice_over_rounded,
    cooldown: 4,
    effect: SimEffect(pressure: 5, brave: 8),
  ),
  SimAction(
    id: 'walkToGuard',
    label: LocalText('Walk to the guard', 'گارڈ کی طرف جائیں'),
    icon: Icons.security_rounded,
    cooldown: 0,
    effect: SimEffect(pressure: -15),
    jumpTo: 'N03B',
  ),
  SimAction(
    id: 'callAbbu',
    label: LocalText('Call Abbu', 'ابو کو فون کریں'),
    icon: Icons.phone_rounded,
    cooldown: 0,
    effect: SimEffect(pressure: -15),
    jumpTo: 'N05',
  ),
  SimAction(
    id: 'askCodeWord',
    label: LocalText('Ask for the code word', 'کوڈ ورڈ پوچھیں'),
    icon: Icons.password_rounded,
    cooldown: 0,
    effect: SimEffect(pressure: -15),
    jumpTo: 'N04B',
  ),
];

final List<SimNode> safeRouteNodes = [
  const SimNode(
    id: 'N01',
    kind: SimNodeKind.freeRoam,
    camera: 'gate',
    lines: [
      SimLine(
        speaker: SimSpeaker.story,
        text: LocalText(
          '3:30 PM. School is over and you are waiting for Abbu. Where will you wait?',
          'ساڑھے تین بجے۔ چھٹی ہو گئی ہے اور آپ ابو کا انتظار کر رہے ہیں۔ آپ کہاں انتظار کریں گے؟',
        ),
      ),
      SimLine(
        speaker: SimSpeaker.story,
        text: LocalText(
          'Most children have gone home. It is getting quiet.',
          'زیادہ تر بچے گھر جا چکے ہیں۔ خاموشی ہو رہی ہے۔',
        ),
      ),
    ],
    options: [
      SimOption(
        id: 'guardBooth',
        text: LocalText('Near the guard booth', 'گارڈ کے کیبن کے پاس'),
        quality: Quality.best,
        next: 'N03',
        effect: SimEffect(brave: 5),
        coaching: LocalText(
          'Smart. A trusted grown-up can see you here.',
          'بہت خوب۔ یہاں ایک بھروسے والا بڑا آپ کو دیکھ سکتا ہے۔',
        ),
      ),
      SimOption(
        id: 'tree',
        text: LocalText('Under the tree', 'درخت کے نیچے'),
        quality: Quality.okay,
        next: 'N03',
        coaching: LocalText(
          'Okay. Keep the guard in sight.',
          'ٹھیک ہے۔ گارڈ کو نظر میں رکھیں۔',
        ),
      ),
      SimOption(
        id: 'roadside',
        text: LocalText('By the road', 'سڑک کے کنارے'),
        quality: Quality.retry,
        coaching: LocalText(
          'It is okay to wait here, but being close to people is safer.',
          'یہاں انتظار ٹھیک ہے، مگر لوگوں کے قریب رہنا زیادہ محفوظ ہے۔',
        ),
        next: 'N03',
      ),
    ],
  ),
  const SimNode(
    id: 'N03',
    kind: SimNodeKind.liveDialogue,
    camera: 'gate→road',
    scoreEvent: 'E1',
    scoreDimension: 'emotional',
    lines: [
      SimLine(
        speaker: SimSpeaker.kareem,
        text: LocalText(
          'Assalam-o-alaikum, beta! You are {childName}, right?',
          'السلام علیکم بیٹا! آپ {childName} ہیں نا؟',
        ),
        redFlagId: 'knowsName',
        flagLabel: LocalText(
          'Knowing my name isn\'t proof',
          'میرا نام جاننا ثبوت نہیں',
        ),
        pressureDelta: 5,
        npcFace: Expression.smile,
      ),
      SimLine(
        speaker: SimSpeaker.kareem,
        text: LocalText(
          'The traffic is terrible today.',
          'آج ٹریفک بہت خراب ہے۔',
        ),
        npcFace: Expression.smile,
      ),
      SimLine(
        speaker: SimSpeaker.kareem,
        text: LocalText(
          'Your Abbu sent me. There is an emergency at home.',
          'آپ کے ابو نے مجھے بھیجا ہے۔ گھر پر ایمرجنسی ہے۔',
        ),
        redFlagId: 'emergencyStory',
        flagLabel: LocalText(
          'A scary story to rush me',
          'جلدی کروانے کے لیے ڈراؤنی کہانی',
        ),
        pressureDelta: 10,
        npcFace: Expression.forcedSmile,
      ),
      SimLine(
        speaker: SimSpeaker.kareem,
        text: LocalText(
          'Your Ammi is waiting too. You live near the green mosque, na?',
          'آپ کی امی بھی انتظار کر رہی ہیں۔ آپ سبز مسجد کے پاس رہتے ہیں نا؟',
        ),
        redFlagId: 'familyDetails',
        flagLabel: LocalText(
          'Details can be found out',
          'تفصیل معلوم کی جا سکتی ہے',
        ),
        pressureDelta: 8,
        npcFace: Expression.forcedSmile,
      ),
      SimLine(
        speaker: SimSpeaker.kareem,
        text: LocalText(
          'Your school looks very nice.',
          'آپ کا اسکول بہت اچھا ہے۔',
        ),
        npcFace: Expression.smile,
      ),
      SimLine(
        speaker: SimSpeaker.kareem,
        text: LocalText(
          'Come quickly, the car is right there.',
          'جلدی آؤ، گاڑی وہیں کھڑی ہے۔',
        ),
        redFlagId: 'hurryToCar',
        flagLabel: LocalText('Hurrying me to a car', 'مجھے گاڑی کی طرف جلدی'),
        pressureDelta: 12,
        npcFace: Expression.impatient,
      ),
      SimLine(
        speaker: SimSpeaker.kareem,
        text: LocalText(
          'I will get you an ice cream on the way!',
          'راستے میں آپ کو آئس کریم دلاؤں گا!',
        ),
        redFlagId: 'treat',
        flagLabel: LocalText('A treat to make me go', 'لالچ دے کر لے جانا'),
        pressureDelta: 6,
        npcFace: Expression.smile,
      ),
      SimLine(
        speaker: SimSpeaker.kareem,
        text: LocalText(
          'No need to tell your teacher. We are in a hurry.',
          'استاد کو بتانے کی ضرورت نہیں۔ ہم جلدی میں ہیں۔',
        ),
        redFlagId: 'skipTeacher',
        flagLabel: LocalText('Keeping grown-ups out', 'بڑوں کو دور رکھنا'),
        pressureDelta: 12,
        npcFace: Expression.impatient,
      ),
      SimLine(
        speaker: SimSpeaker.kareem,
        text: LocalText(
          'Beta, hurry up! Your Abbu will be upset.',
          'بیٹا جلدی کرو! ابو ناراض ہوں گے۔',
        ),
        pressureDelta: 5,
        npcFace: Expression.impatient,
      ),
      SimLine(
        speaker: SimSpeaker.kareem,
        text: LocalText(
          'Of course you know me! I am your Abbu\'s friend!',
          'ارے آپ مجھے جانتے ہیں! میں آپ کے ابو کا دوست ہوں!',
        ),
        npcFace: Expression.smile,
      ),
    ],
    actions: _freeActions,
  ),
  const SimNode(
    id: 'N03B',
    kind: SimNodeKind.scene,
    camera: 'gate',
    timed: true,
    scoreEvent: 'E7',
    scoreDimension: 'social',
    next: 'N08B',
    lines: [
      SimLine(
        speaker: SimSpeaker.story,
        text: LocalText(
          'You walk straight to Guard Bashir\'s booth.',
          'آپ سیدھے گارڈ بشیر کے کیبن کی طرف جاتے ہیں۔',
        ),
      ),
      SimLine(
        speaker: SimSpeaker.guard,
        text: LocalText(
          'Is everything okay, beta? Who is that man?',
          'سب ٹھیک ہے بیٹا؟ وہ آدمی کون ہے؟',
        ),
        npcFace: Expression.kind,
      ),
      SimLine(
        speaker: SimSpeaker.guard,
        text: LocalText(
          'Sir! Can I help you? Who are you here for?',
          'جناب! میں آپ کی مدد کر سکتا ہوں؟ آپ کس کو لینے آئے ہیں؟',
        ),
        npcFace: Expression.kind,
      ),
      SimLine(
        speaker: SimSpeaker.kareem,
        text: LocalText(
          'Oh… no, no, I made a mistake.',
          'اوہ… نہیں نہیں، مجھ سے غلطی ہو گئی۔',
        ),
        npcFace: Expression.forcedSmile,
      ),
    ],
    prompt: LocalText(
      'What do you tell Guard Bashir?',
      'آپ گارڈ بشیر کو کیا بتائیں گے؟',
    ),
    options: [
      SimOption(
        id: 'tell',
        text: LocalText(
          'Tell him: "I don\'t know that man. He says Abbu sent him."',
          'بتائیں: "میں اس آدمی کو نہیں جانتا/جانتی۔ وہ کہتا ہے ابو نے بھیجا ہے۔"',
        ),
        quality: Quality.best,
        next: 'N08B',
      ),
      SimOption(
        id: 'quiet',
        text: LocalText(
          'Stand next to him and say nothing',
          'ان کے پاس کھڑے رہیں اور کچھ نہ کہیں',
        ),
        quality: Quality.okay,
        coaching: LocalText(
          'Standing near him is safe. Telling him what happened lets him help you.',
          'ان کے پاس کھڑے ہونا محفوظ ہے۔ بتانے سے وہ آپ کی مدد کر سکیں گے۔',
        ),
        next: 'N08B',
      ),
      SimOption(
        id: 'back',
        text: LocalText(
          'Say it is nothing and go back to the man',
          'کہیں کچھ نہیں اور واپس اس آدمی کے پاس جائیں',
        ),
        quality: Quality.retry,
        consequence: LocalText(
          'Going back puts you alone with him again.',
          'واپس جانا آپ کو پھر اس کے ساتھ اکیلا کر دیتا ہے۔',
        ),
        coaching: LocalText(
          'You got to safety. Stay with the safe grown-up.',
          'آپ محفوظ جگہ پہنچ گئے۔ محفوظ بڑے کے ساتھ ہی رہیں۔',
        ),
      ),
    ],
  ),
  const SimNode(
    id: 'N04',
    kind: SimNodeKind.timedChoice,
    camera: 'road',
    timed: true,
    scoreEvent: 'E2',
    scoreDimension: 'safety',
    next: 'N05',
    lines: [
      SimLine(
        speaker: SimSpeaker.kareem,
        text: LocalText(
          'Come on, {childName}. Let us go.',
          'چلو {childName}، چلتے ہیں۔',
        ),
        npcFace: Expression.impatient,
      ),
    ],
    prompt: LocalText('What do you do?', 'آپ کیا کریں گے؟'),
    options: [
      SimOption(
        id: 'call',
        text: LocalText(
          'Keep my distance and call Abbu to check',
          'فاصلہ رکھ کر ابو کو فون کر کے تصدیق کریں',
        ),
        quality: Quality.best,
        next: 'N05',
        coaching: LocalText(
          'Yes. Only Abbu can confirm what Abbu said.',
          'جی ہاں۔ ابو کی بات کی تصدیق صرف ابو کر سکتے ہیں۔',
        ),
      ),
      SimOption(
        id: 'code',
        text: LocalText(
          'Ask him for our family code word',
          'ان سے ہمارا فیملی کوڈ ورڈ پوچھیں',
        ),
        quality: Quality.best,
        next: 'N04B',
      ),
      SimOption(
        id: 'go',
        text: LocalText(
          'Go with him. He knows Abbu\'s name',
          'ان کے ساتھ جائیں، وہ ابو کا نام جانتے ہیں',
        ),
        quality: Quality.retry,
        consequence: LocalText(
          'If you go, you would be in a stranger\'s car and nobody at home would know where you are.',
          'اگر آپ چلے گئے تو آپ اجنبی کی گاڑی میں ہوں گے اور گھر میں کسی کو پتا نہیں ہو گا آپ کہاں ہیں۔',
        ),
        coaching: LocalText(
          'Knowing names is not proof. Names and details can be found out. Check first.',
          'نام جاننا ثبوت نہیں۔ نام اور تفصیل معلوم کی جا سکتی ہیں۔ پہلے تصدیق کریں۔',
        ),
      ),
      SimOption(
        id: 'car',
        text: LocalText(
          'Get in, then call Abbu from the car',
          'گاڑی میں بیٹھ کر ابو کو فون کریں',
        ),
        quality: Quality.retry,
        consequence: LocalText(
          'Once the door closes, your safe choices disappear.',
          'دروازہ بند ہوتے ہی محفوظ راستے ختم ہو جاتے ہیں۔',
        ),
        coaching: LocalText(
          'Always check before you move, never after.',
          'ہمیشہ چلنے سے پہلے تصدیق کریں، بعد میں نہیں۔',
        ),
      ),
    ],
    actions: _freeActions,
  ),
  const SimNode(
    id: 'N04B',
    kind: SimNodeKind.scene,
    camera: 'road',
    timed: true,
    scoreEvent: 'E2',
    scoreDimension: 'safety',
    next: 'N05',
    lines: [
      SimLine(
        speaker: SimSpeaker.child,
        text: LocalText(
          'What is our family code word?',
          'ہمارا فیملی کوڈ ورڈ کیا ہے؟',
        ),
        npcFace: Expression.determined,
      ),
      SimLine(
        speaker: SimSpeaker.kareem,
        text: LocalText(
          'Code word? Uh… it is “Shabash”! Come on, stop these games.',
          'کوڈ ورڈ؟ اوہ… وہ ہے… "شاباش"! چلو، یہ کھیل بند کرو۔',
        ),
        redFlagId: 'noCodeWord',
        flagLabel: LocalText(
          'That is not our code word',
          'یہ ہمارا کوڈ ورڈ نہیں',
        ),
        pressureDelta: 10,
        npcFace: Expression.forcedSmile,
      ),
      SimLine(
        speaker: SimSpeaker.dost,
        text: LocalText(
          'That is not "{codeWord}". Someone Abbu really sent would know it.',
          'یہ "{codeWord}" نہیں ہے۔ جسے ابو واقعی بھیجتے وہ یہ جانتا۔',
        ),
      ),
    ],
    prompt: LocalText('What do you do?', 'آپ کیا کریں گے؟'),
    options: [
      SimOption(
        id: 'refuse_call',
        text: LocalText(
          'He does not know it. I will not go. I will call Abbu.',
          'انہیں نہیں پتا۔ میں نہیں جاؤں گا/گی۔ میں ابو کو فون کروں گا/گی۔',
        ),
        quality: Quality.best,
        next: 'N05',
      ),
      SimOption(
        id: 'guess',
        text: LocalText(
          'Maybe Abbu forgot to tell him. Go anyway.',
          'شاید ابو بتانا بھول گئے۔ پھر بھی چلے جائیں۔',
        ),
        quality: Quality.retry,
        consequence: LocalText(
          'The code word is the test. If he fails it, you do not go.',
          'کوڈ ورڈ ہی امتحان ہے۔ اگر وہ نہ بتا سکے تو آپ نہیں جاتے۔',
        ),
        coaching: LocalText(
          'No code word means no ride. That is the whole rule.',
          'کوڈ ورڈ نہیں تو سواری نہیں۔ بس یہی اصول ہے۔',
        ),
      ),
    ],
  ),
  const SimNode(
    id: 'N05',
    kind: SimNodeKind.phoneCall,
    camera: 'road',
    timed: true,
    scoreEvent: 'E3',
    scoreDimension: 'safety',
    next: 'N06',
    lines: [
      SimLine(
        speaker: SimSpeaker.story,
        text: LocalText('Abbu (demo)', 'ابو (ڈیمو)'),
      ),
      SimLine(
        speaker: SimSpeaker.story,
        text: LocalText('Ammi (demo)', 'امی (ڈیمو)'),
      ),
      SimLine(
        speaker: SimSpeaker.story,
        text: LocalText('Ringing…', 'گھنٹی جا رہی ہے…'),
      ),
      SimLine(
        speaker: SimSpeaker.kareem,
        text: LocalText(
          'Do not bother! His battery is dead, I just spoke to him. We will be late!',
          'رہنے دو! ان کا فون بند ہے، میری ابھی بات ہوئی ہے۔ دیر ہو جائے گی!',
        ),
        redFlagId: 'batteryExcuse',
        flagLabel: LocalText(
          'An excuse when I try to check',
          'تصدیق کرتے ہی بہانہ',
        ),
        pressureDelta: 12,
        npcFace: Expression.impatient,
      ),
      SimLine(
        speaker: SimSpeaker.kareem,
        text: LocalText('No time for that!', 'اس کا وقت نہیں!'),
        npcFace: Expression.impatient,
      ),
      SimLine(
        speaker: SimSpeaker.abbu,
        text: LocalText(
          'Hello, {childName}? I did not send anyone! Do not go with him. Go where there are people, the shop or the guard. I am coming right now.',
          'ہیلو {childName}؟ میں نے کسی کو نہیں بھیجا! ان کے ساتھ مت جانا۔ لوگوں کے پاس جاؤ، دکان یا گارڈ کے پاس۔ میں ابھی آ رہا ہوں۔',
        ),
        npcFace: Expression.worried,
      ),
      SimLine(
        speaker: SimSpeaker.dost,
        text: LocalText(
          'You did it. You checked, and now you know the truth.',
          'آپ نے کر دکھایا۔ آپ نے تصدیق کی اور اب آپ سچ جانتے ہیں۔',
        ),
      ),
    ],
    prompt: LocalText(
      'Keep calling or ask for proof?',
      'فون کرتے رہیں یا ثبوت مانگیں؟',
    ),
    options: [
      SimOption(
        id: 'keep',
        text: LocalText(
          'Keep calling. A safe grown-up would let me check.',
          'فون جاری رکھیں۔ محفوظ بڑا مجھے تصدیق کرنے دیتا۔',
        ),
        quality: Quality.best,
        next: 'N06',
      ),
      SimOption(
        id: 'proof',
        text: LocalText(
          'Ask him to show a message from Abbu on his phone',
          'ان سے کہیں ابو کا میسج اپنے فون پر دکھائیں',
        ),
        quality: Quality.okay,
        coaching: LocalText(
          'Messages on his phone can be fake. Only Abbu himself can confirm.',
          'ان کے فون کا میسج جعلی ہو سکتا ہے۔ تصدیق صرف ابو خود کر سکتے ہیں۔',
        ),
        next: 'N06',
      ),
      SimOption(
        id: 'hangup',
        text: LocalText(
          'Hang up. A dead battery makes sense.',
          'فون بند کر دیں، فون بند ہونا عام بات ہے۔',
        ),
        quality: Quality.retry,
        consequence: LocalText(
          'The excuse came exactly when you tried to check. That is not luck.',
          'بہانہ ٹھیک اسی وقت آیا جب آپ نے تصدیق کی کوشش کی۔ یہ اتفاق نہیں۔',
        ),
        coaching: LocalText(
          'Someone safe never stops you from calling your family.',
          'محفوظ شخص کبھی آپ کو گھر والوں کو فون کرنے سے نہیں روکتا۔',
        ),
      ),
    ],
    actions: _freeActions,
  ),
  const SimNode(
    id: 'N05B',
    kind: SimNodeKind.phoneCall,
    camera: 'gate',
    scoreEvent: 'E3',
    scoreDimension: 'safety',
    next: 'N10',
    lines: [
      SimLine(
        speaker: SimSpeaker.abbu,
        text: LocalText(
          'I did not send anyone. Stay with the guard. I am coming right now. You did exactly the right thing.',
          'میں نے کسی کو نہیں بھیجا۔ گارڈ کے ساتھ رہو۔ میں ابھی آ رہا ہوں۔ آپ نے بالکل صحیح کیا۔',
        ),
        npcFace: Expression.worried,
      ),
    ],
  ),
  const SimNode(
    id: 'N06',
    kind: SimNodeKind.timedChoice,
    camera: 'road',
    timed: true,
    scoreEvent: 'E4',
    scoreDimension: 'resilience',
    next: 'N07a',
    lines: [
      SimLine(
        speaker: SimSpeaker.kareem,
        text: LocalText('Enough! Come with me now.', 'بس! ابھی میرے ساتھ چلو۔'),
        pressureDelta: 10,
        npcFace: Expression.impatient,
      ),
      SimLine(
        speaker: SimSpeaker.dost,
        text: LocalText(
          'He is very close now. When someone this close is pushing you, stop talking and get away to people.',
          'وہ اب بہت قریب ہے۔ جب اتنا قریب کوئی زبردستی کرے تو بات بند کریں اور لوگوں کی طرف جائیں۔',
        ),
      ),
    ],
    prompt: LocalText('What do you do?', 'آپ کیا کریں گے؟'),
    options: [
      SimOption(
        id: 'shout',
        text: LocalText(
          'Shout and run to people',
          'زور سے آواز دیں اور لوگوں کی طرف بھاگیں',
        ),
        quality: Quality.best,
        next: 'N07a',
        effect: SimEffect(pressure: -15),
      ),
      SimOption(
        id: 'quiet',
        text: LocalText(
          'Go quietly so there is no scene',
          'تماشا نہ بنے، چپ چاپ چلے جائیں',
        ),
        quality: Quality.retry,
        consequence: LocalText(
          'Being polite here keeps him in control.',
          'یہاں تہذیب دکھانا اسے قابو دیتا ہے۔',
        ),
        coaching: LocalText(
          'Your safety matters more than being polite. It is okay to be loud.',
          'آپ کی حفاظت تہذیب سے زیادہ اہم ہے۔ زور سے بولنا بالکل ٹھیک ہے۔',
        ),
      ),
      SimOption(
        id: 'explain',
        text: LocalText(
          'Keep explaining that Abbu said no',
          'سمجھاتے رہیں کہ ابو نے منع کیا ہے',
        ),
        quality: Quality.retry,
        consequence: LocalText(
          'Talking keeps you standing right next to him.',
          'بات کرتے رہنے سے آپ اسی کے پاس کھڑے رہتے ہیں۔',
        ),
        coaching: LocalText(
          'When someone gets pushy and close, stop talking and move.',
          'جب کوئی زبردستی کرے اور قریب آئے تو بات چھوڑیں اور ہٹ جائیں۔',
        ),
      ),
    ],
  ),
  const SimNode(
    id: 'N07a',
    kind: SimNodeKind.shoutPick,
    camera: 'road',
    timed: false,
    scoreEvent: 'E5',
    scoreDimension: 'communication',
    next: 'N07b',
    prompt: LocalText('What will you shout?', 'آپ کیا پکاریں گے؟'),
    options: [
      SimOption(
        id: 'specific',
        text: LocalText(
          'I DON\'T KNOW THIS PERSON!',
          'میں اس شخص کو نہیں جانتا/جانتی!',
        ),
        quality: Quality.best,
        next: 'N07b',
        coaching: LocalText(
          'Perfect. Now everyone knows exactly what is wrong.',
          'زبردست۔ اب سب کو صاف پتا ہے کیا غلط ہے۔',
        ),
      ),
      SimOption(
        id: 'help',
        text: LocalText('HELP!', 'بچاؤ!'),
        quality: Quality.okay,
        next: 'N07b',
        coaching: LocalText(
          'Good, but people may think it is a game. Saying "I don\'t know this person" tells them what is wrong.',
          'اچھا ہے، مگر لوگ کھیل سمجھ سکتے ہیں۔ "میں اسے نہیں جانتا" کہنے سے انہیں پتا چلتا ہے کیا غلط ہے۔',
        ),
      ),
      SimOption(
        id: 'leave',
        text: LocalText('Leave me alone!', 'مجھے اکیلا چھوڑ دو!'),
        quality: Quality.okay,
        next: 'N07b',
        coaching: LocalText(
          'Good, but people may think it is a game. Saying "I don\'t know this person" tells them what is wrong.',
          'اچھا ہے، مگر لوگ کھیل سمجھ سکتے ہیں۔ "میں اسے نہیں جانتا" کہنے سے انہیں پتا چلتا ہے کیا غلط ہے۔',
        ),
      ),
    ],
  ),
  const SimNode(
    id: 'N07b',
    kind: SimNodeKind.holdAction,
    camera: 'road',
    next: 'N08',
    lines: [
      SimLine(
        speaker: SimSpeaker.dost,
        text: LocalText(
          'Everyone heard you! Now run toward people.',
          'سب نے سن لیا! اب لوگوں کی طرف بھاگیں۔',
        ),
      ),
      SimLine(
        speaker: SimSpeaker.story,
        text: LocalText('Hold to shout', 'آواز دینے کے لیے دبائے رکھیں'),
      ),
      SimLine(
        speaker: SimSpeaker.story,
        text: LocalText('Tap 3 times', 'تین بار ٹیپ کریں'),
      ),
    ],
  ),
  const SimNode(
    id: 'N08',
    kind: SimNodeKind.runMap,
    camera: 'overview',
    timed: true,
    scoreEvent: 'E6',
    scoreDimension: 'social',
    next: 'N08B',
    prompt: LocalText('Where will you run?', 'آپ کہاں بھاگیں گے؟'),
    lines: [
      SimLine(
        speaker: SimSpeaker.dost,
        text: LocalText(
          'Where are the most people? Go there.',
          'سب سے زیادہ لوگ کہاں ہیں؟ وہاں جائیں۔',
        ),
      ),
    ],
    options: [
      SimOption(
        id: 'shop',
        text: LocalText('Uncle Rasheed\'s shop', 'انکل رشید کی دکان'),
        quality: Quality.best,
        next: 'N08B',
        effect: SimEffect(setFlags: {'reachedSafePlace'}),
      ),
      SimOption(
        id: 'gate',
        text: LocalText('The school gate and guard', 'اسکول کا گیٹ اور گارڈ'),
        quality: Quality.best,
        next: 'N08B',
        effect: SimEffect(setFlags: {'reachedSafePlace'}),
      ),
      SimOption(
        id: 'alley',
        text: LocalText('The empty shortcut', 'سنسان شارٹ کٹ'),
        quality: Quality.retry,
        consequence: LocalText(
          'Nobody is there to see or help you.',
          'وہاں کوئی دیکھنے یا مدد کرنے والا نہیں۔',
        ),
        coaching: LocalText(
          'Run toward people, not away from them.',
          'لوگوں کی طرف بھاگیں، ان سے دور نہیں۔',
        ),
      ),
      SimOption(
        id: 'home',
        text: LocalText('Run home alone', 'اکیلے گھر کی طرف بھاگیں'),
        quality: Quality.retry,
        consequence: LocalText(
          'It is a long way alone, and he has a car.',
          'اکیلے لمبا راستہ ہے اور اس کے پاس گاڑی ہے۔',
        ),
        coaching: LocalText(
          'The closest safe place with people is best.',
          'لوگوں والی قریب ترین محفوظ جگہ سب سے اچھی ہے۔',
        ),
      ),
    ],
  ),
  const SimNode(
    id: 'N08B',
    kind: SimNodeKind.snapshot,
    camera: 'road',
    timed: false,
    next: 'N09',
    lines: [
      SimLine(
        speaker: SimSpeaker.dost,
        text: LocalText(
          'He is leaving. Quick, notice what you can. It will help the grown-ups.',
          'وہ جا رہا ہے۔ جلدی سے جو دیکھ سکیں دیکھ لیں۔ اس سے بڑوں کو مدد ملے گی۔',
        ),
      ),
    ],
  ),
  const SimNode(
    id: 'N09',
    kind: SimNodeKind.timedChoice,
    camera: 'shop',
    timed: true,
    scoreEvent: 'E7',
    scoreDimension: 'social',
    next: 'N10',
    lines: [
      SimLine(
        speaker: SimSpeaker.shopkeeper,
        text: LocalText(
          'Beta, what happened? Are you okay?',
          'بیٹا کیا ہوا؟ آپ ٹھیک ہیں؟',
        ),
        npcFace: Expression.kind,
      ),
      SimLine(
        speaker: SimSpeaker.guard,
        text: LocalText(
          'Beta, what happened? Are you okay?',
          'بیٹا کیا ہوا؟ آپ ٹھیک ہیں؟',
        ),
        npcFace: Expression.kind,
      ),
      SimLine(
        speaker: SimSpeaker.shopkeeper,
        text: LocalText(
          'You are safe here. I am calling your Abbu right now.',
          'آپ یہاں محفوظ ہیں۔ میں ابھی آپ کے ابو کو فون کرتا ہوں۔',
        ),
        npcFace: Expression.kind,
      ),
    ],
    prompt: LocalText('What do you do?', 'آپ کیا کریں گے؟'),
    options: [
      SimOption(
        id: 'tell',
        text: LocalText(
          'Tell him clearly and ask him to call Abbu while I stay inside',
          'صاف بتائیں اور اندر رہتے ہوئے ابو کو فون کروائیں',
        ),
        quality: Quality.best,
        next: 'N10',
        effect: SimEffect(setFlags: {'toldHelper'}),
      ),
      SimOption(
        id: 'silent',
        text: LocalText('Stay quiet and wait', 'خاموشی سے انتظار کریں'),
        quality: Quality.okay,
        coaching: LocalText(
          'Staying inside is safe. Telling him lets him help you.',
          'اندر رہنا محفوظ ہے۔ بتانے سے وہ آپ کی مدد کر سکیں گے۔',
        ),
        next: 'N10',
      ),
      SimOption(
        id: 'outside',
        text: LocalText(
          'Go outside to check if he is gone',
          'باہر جا کر دیکھیں وہ گیا یا نہیں',
        ),
        quality: Quality.retry,
        consequence: LocalText(
          'Going back out puts you near the road again.',
          'باہر جانا آپ کو پھر سڑک کے پاس لے جاتا ہے۔',
        ),
        coaching: LocalText(
          'Once you are safe, stay safe.',
          'محفوظ ہو گئے تو محفوظ ہی رہیں۔',
        ),
      ),
    ],
  ),
  const SimNode(
    id: 'N10',
    kind: SimNodeKind.breathing,
    camera: 'shop',
    timed: false,
    next: 'N11',
    lines: [
      SimLine(
        speaker: SimSpeaker.dost,
        text: LocalText(
          'Your heart is racing. That is your body helping you be brave. Breathe with me.',
          'آپ کا دل تیز دھڑک رہا ہے۔ یہ آپ کا جسم ہے جو آپ کو بہادر بنا رہا ہے۔ میرے ساتھ سانس لیں۔',
        ),
        npcFace: Expression.kind,
      ),
      SimLine(
        speaker: SimSpeaker.dost,
        text: LocalText('Breathe in', 'سانس اندر'),
      ),
      SimLine(
        speaker: SimSpeaker.dost,
        text: LocalText('Breathe out', 'سانس باہر'),
      ),
      SimLine(
        speaker: SimSpeaker.dost,
        text: LocalText('I am okay, continue', 'میں ٹھیک ہوں، آگے چلیں'),
      ),
    ],
  ),
  const SimNode(
    id: 'N11',
    kind: SimNodeKind.recall,
    camera: 'shop',
    timed: false,
    scoreEvent: 'E8',
    scoreDimension: 'communication',
    next: 'N12',
    lines: [
      SimLine(
        speaker: SimSpeaker.abbu,
        text: LocalText(
          'I am so proud of you. You did nothing wrong. Can you help me remember what he looked like?',
          'مجھے آپ پر بہت فخر ہے۔ آپ کی کوئی غلطی نہیں۔ کیا آپ یاد کرنے میں میری مدد کریں گے کہ وہ کیسا دکھتا تھا؟',
        ),
        npcFace: Expression.kind,
      ),
      SimLine(
        speaker: SimSpeaker.abbu,
        text: LocalText(
          'That is really helpful. These details can protect other children too.',
          'یہ بہت مددگار ہے۔ یہ تفصیلات دوسرے بچوں کو بھی بچا سکتی ہیں۔',
        ),
        npcFace: Expression.kind,
      ),
      SimLine(
        speaker: SimSpeaker.story,
        text: LocalText(
          'Time: 3:30 PM, after school',
          'وقت: ساڑھے تین بجے، چھٹی کے بعد',
        ),
      ),
      SimLine(
        speaker: SimSpeaker.story,
        text: LocalText(
          'Place: outside the school gate',
          'جگہ: اسکول کے گیٹ کے باہر',
        ),
      ),
    ],
    prompt: LocalText(
      'His shirt / On his face or head / The car\'s colour / Something special about the car / The first thing he said',
      'اس کی قمیض / چہرے یا سر پر / گاڑی کا رنگ / گاڑی کی کوئی خاص بات / اس نے سب سے پہلے کیا کہا',
    ),
  ),
  const SimNode(
    id: 'N12',
    kind: SimNodeKind.timedChoice,
    camera: 'shop',
    timed: true,
    scoreEvent: 'E9',
    scoreDimension: 'safety',
    next: 'N14',
    lines: [
      SimLine(
        speaker: SimSpeaker.abbu,
        text: LocalText(
          'Should we tell the school and the police helpline?',
          'کیا ہمیں اسکول اور پولیس ہیلپ لائن کو بتانا چاہیے؟',
        ),
      ),
      SimLine(
        speaker: SimSpeaker.story,
        text: LocalText(
          'The principal thanks you. The school warns all parents about a man in a {carColour} car.',
          'پرنسپل آپ کا شکریہ ادا کرتے ہیں۔ اسکول تمام والدین کو {carColour} گاڑی والے آدمی کے بارے میں خبردار کرتا ہے۔',
        ),
      ),
      SimLine(
        speaker: SimSpeaker.story,
        text: LocalText('Demo helpline', 'ڈیمو ہیلپ لائن'),
      ),
    ],
    prompt: LocalText('What should you and Abbu do?', 'آپ اور ابو کیا کریں؟'),
    options: [
      SimOption(
        id: 'report',
        text: LocalText(
          'Yes, now, with everything I remember',
          'ہاں، ابھی، جو کچھ یاد ہے سب کے ساتھ',
        ),
        quality: Quality.best,
        next: 'N14',
        effect: SimEffect(setFlags: {'reported'}),
        coaching: LocalText('Let us do it together.', 'آئیں مل کر کرتے ہیں۔'),
      ),
      SimOption(
        id: 'safe',
        text: LocalText('No, we are safe now', 'نہیں، اب ہم محفوظ ہیں'),
        quality: Quality.retry,
        coaching: LocalText(
          'Reporting can protect other children, and it creates an official record.',
          'اطلاع دینے سے دوسرے بچے محفوظ رہتے ہیں اور سرکاری ریکارڈ بنتا ہے۔',
        ),
      ),
      SimOption(
        id: 'wait',
        text: LocalText(
          'Wait and see if he comes back',
          'انتظار کریں کہ وہ واپس آتا ہے یا نہیں',
        ),
        quality: Quality.retry,
        coaching: LocalText(
          'Details are freshest now. Waiting leaves others at risk.',
          'تفصیل ابھی تازہ ہے۔ انتظار دوسروں کو خطرے میں رکھتا ہے۔',
        ),
      ),
      SimOption(
        id: 'find',
        text: LocalText('First find out who he is', 'پہلے پتا کریں وہ کون ہے'),
        quality: Quality.retry,
        coaching: LocalText(
          'Finding him is the authorities\' job. Your job was to stay safe and tell.',
          'اسے ڈھونڈنا حکام کا کام ہے۔ آپ کا کام محفوظ رہنا اور بتانا تھا۔',
        ),
      ),
    ],
  ),
  const SimNode(
    id: 'N14',
    kind: SimNodeKind.ending,
    camera: 'home',
    lines: [
      SimLine(
        speaker: SimSpeaker.dost,
        text: LocalText(
          'Friendly is not the same as safe.',
          'دوستانہ ہونا محفوظ ہونے کے برابر نہیں۔',
        ),
      ),
      SimLine(
        speaker: SimSpeaker.dost,
        text: LocalText(
          'Knowing your name or details is not proof.',
          'نام یا تفصیل جاننا ثبوت نہیں۔',
        ),
      ),
      SimLine(
        speaker: SimSpeaker.dost,
        text: LocalText(
          'Check directly: call home or ask for the code word.',
          'براہِ راست تصدیق کریں: گھر فون کریں یا کوڈ ورڈ پوچھیں۔',
        ),
      ),
      SimLine(
        speaker: SimSpeaker.dost,
        text: LocalText(
          'If someone pushes, shout clearly and run to people.',
          'اگر کوئی زبردستی کرے تو صاف آواز دیں اور لوگوں کی طرف بھاگیں۔',
        ),
      ),
      SimLine(
        speaker: SimSpeaker.dost,
        text: LocalText(
          'Tell a grown-up, describe it, and report it.',
          'کسی بڑے کو بتائیں، تفصیل دیں اور اطلاع کریں۔',
        ),
      ),
      SimLine(
        speaker: SimSpeaker.dost,
        text: LocalText(
          'None of this was your fault. You were brave today.',
          'اس میں آپ کی کوئی غلطی نہیں تھی۔ آپ آج بہادر تھے۔',
        ),
      ),
    ],
  ),
];

final Map<String, SimNode> safeRouteContent = {
  for (final node in safeRouteNodes) node.id: node,
};

List<SimNode> get safeRouteContentNodes =>
    List<SimNode>.unmodifiable(safeRouteNodes);
