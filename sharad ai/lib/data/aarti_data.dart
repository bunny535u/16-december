import 'package:flutter/material.dart';
import '../models/aarti_item.dart';

const List<AartiItem> kDevotionalCollection = [
  AartiItem(
    id: 'bhagwat_aarti',
    titleHi: 'श्री भागवत भगवान की आरती',
    titleEn: 'Shri Bhagwat Bhagwan Ki Aarti',
    deity: 'श्रीमद्भागवत महापुराण',
    category: DevotionalCategory.aarti,
    accentColor: Color(0xFFFF9800),
    iconEmoji: '📿',
    significance:
        'पंडित राकेश शर्मा (लाला ममा), खमरौंध द्वारा कथा समापन में गाई जाने वाली अत्यंत पावन श्रीमद्भागवत महापुराण की आरती।',
    lyricsHi: '''श्री भागवत भगवान की है आरती,
पापियों को पाप से है तारती।

ये अमर ग्रंथ ये मुक्ति पंथ,
ये पंचम वेद निराला,
नव ज्योति जगाने वाला।
हरि नाम यही हरि धाम यही,
जग के मंगल की आरती,
पापियों को पाप से है तारती॥

ये शान्ति गीत पावन पुनीत,
पापों को मिटाने वाला,
हरि दरश कराने वाला।
ये सुख करनी ये दुख हरनी,
श्री मधुसूदन की आरती,
पापियों को पाप से है तारती॥

ये मधुर बोल जग फंद खोल,
सन्मार्ग दिखाने वाला,
बिगड़ी को बनाने वाला।
श्री राम यही घनश्याम यही,
प्रभु के महिमा की आरती,
पापियों को पाप से है तारती॥''',
    lyricsHinglish: '''Shri Bhagwat Bhagwan ki hai aarti,
Papiyon ko paap se hai taarti.

Ye amar granth ye mukti panth,
Ye pancham ved nirala,
Nav jyoti jagane wala.
Hari naam yahi Hari dham yahi,
Jag ke mangal ki aarti,
Papiyon ko paap se hai taarti.

Ye shanti geet paavan puneet,
Paapon ko mitane wala,
Hari darash karane wala.
Ye sukh karni ye dukh harni,
Shri Madhusudan ki aarti,
Papiyon ko paap se hai taarti.

Ye madhur bol jag fand khol,
Sanmarg dikhane wala,
Bigdi ko banane wala.
Shri Ram yahi Ghanshyam yahi,
Prabhu ke mahima ki aarti,
Papiyon ko paap se hai taarti.''',
  ),
  AartiItem(
    id: 'ganesh_aarti',
    titleHi: 'गणेश जी की आरती',
    titleEn: 'Jai Ganesh Deva Aarti',
    deity: 'श्री गणेश जी',
    category: DevotionalCategory.aarti,
    accentColor: Color(0xFFFF7043),
    iconEmoji: '🐘',
    significance: 'प्रथम पूज्य विघ्नहर्ता श्री गणेश जी की सर्वप्रथम गाई जाने वाली आरती।',
    lyricsHi: '''जय गणेश जय गणेश, जय गणेश देवा।
माता जाकी पार्वती, पिता महादेवा॥

एक दंत दयावंत, चार भुजा धारी।
माथे सिंदूर सोहे, मूसे की सवारी॥
जय गणेश जय गणेश...

अंधन को आंख देत, कोढ़िन को काया।
बांझन को पुत्र देत, निर्धन को माया॥
जय गणेश जय गणेश...

हार चढ़े, फूल चढ़े, और चढ़े मेवा।
लड्डुअन का भोग लगे, संत करें सेवा॥
जय गणेश जय गणेश...

दीनन की लाज रखो, शंभु सुतकारी।
कामना को पूर्ण करो, जाऊं बलिहारी॥
जय गणेश जय गणेश, जय गणेश देवा।
माता जाकी पार्वती, पिता महादेवा॥''',
    lyricsHinglish: '''Jai Ganesh Jai Ganesh, Jai Ganesh Deva.
Mata jaki Parvati, Pita Mahadeva.

Ek dant dayavant, char bhuja dhari.
Mathe sindoor sohe, moose ki sawari.
Jai Ganesh Jai Ganesh...

Andhan ko aankh det, kodhin ko kaya.
Banjhan ko putra det, nirdhan ko maya.
Jai Ganesh Jai Ganesh...

Haar chadhe, phool chadhe, aur chadhe meva.
Ladduan ka bhog lage, sant karein seva.
Jai Ganesh Jai Ganesh...

Deenan ki laaj rakho, Shambhu sutkari.
Kamna ko purna karo, jaun balihari.
Jai Ganesh Jai Ganesh, Jai Ganesh Deva.''',
  ),
  AartiItem(
    id: 'jagdish_aarti',
    titleHi: 'ॐ जय जगदीश हरे',
    titleEn: 'Om Jai Jagdish Hare',
    deity: 'श्री हरि विष्णु',
    category: DevotionalCategory.aarti,
    accentColor: Color(0xFFFFCA28),
    iconEmoji: '🪷',
    significance: 'प्रातः एवं सायं पूजन के बाद गाई जाने वाली सार्वभौमिक विष्णु आरती।',
    lyricsHi: '''ॐ जय जगदीश हरे, स्वामी जय जगदीश हरे।
भक्त जनों के संकट, क्षण में दूर करे॥

जो ध्यावे फल पावे, दुःख बिनसे मन का।
सुख सम्पति घर आवे, कष्ट मिटे तन का॥
ॐ जय जगदीश हरे...

मात-पिता तुम मेरे, शरण गहूं मैं किसकी।
तुम बिन और न दूजा, आस करूं जिसकी॥
ॐ जय जगदीश हरे...

तुम पूरण परमात्मा, तुम अंतरयामी।
पारब्रह्म परमेश्वर, तुम सबके स्वामी॥
ॐ जय जगदीश हरे...

तुम करुणा के सागर, तुम पालनकर्ता।
मैं मूरख खल कामी, कृपा करो भर्ता॥
ॐ जय जगदीश हरे...

तुम हो एक अगोचर, सबके प्राणपति।
किस विधि मिलूं दयामय, तुमको मैं कुमति॥
ॐ जय जगदीश हरे...

दीनबंधु दुखहर्ता, तुम ठाकुर मेरे।
अपने हाथ उठाओ, द्वार पड़ा तेरे॥
ॐ जय जगदीश हरे...

विषय विकार मिटाओ, पाप हरो देवा।
श्रद्धा भक्ति बढ़ाओ, संतन की सेवा॥
ॐ जय जगदीश हरे, स्वामी जय जगदीश हरे।
भक्त जनों के संकट, क्षण में दूर करे॥''',
    lyricsHinglish: '''Om Jai Jagdish Hare, Swami Jai Jagdish Hare.
Bhakt jano ke sankat, kshan mein door kare.

Jo dhyave phal pave, dukh binse man ka.
Sukh sampati ghar aave, kasht mite tan ka.
Om Jai Jagdish Hare...

Maat-pita tum mere, sharan gahun main kiski.
Tum bin aur na dooja, aas karun jiski.
Om Jai Jagdish Hare...

Tum pooran Parmatma, tum antaryami.
Parbrahm Parmeshwar, tum sabke swami.
Om Jai Jagdish Hare...

Tum karuna ke sagar, tum palankarta.
Main moorakh khal kami, kripa karo bharta.
Om Jai Jagdish Hare...

Deenbandhu dukhharta, tum Thakur mere.
Apne hath uthao, dwar pada tere.
Om Jai Jagdish Hare...''',
  ),
  AartiItem(
    id: 'shiv_aarti',
    titleHi: 'ॐ जय शिव ओंकारा',
    titleEn: 'Om Jai Shiv Omkara',
    deity: 'भगवान शिव',
    category: DevotionalCategory.aarti,
    accentColor: Color(0xFF64B5F6),
    iconEmoji: '🔱',
    significance: 'देवाधिदेव महादेव की प्रिय आरती, विशेषकर सोमवार व रुद्राभिषेक में।',
    lyricsHi: '''ॐ जय शिव ओंकारा, स्वामी जय शिव ओंकारा।
ब्रह्मा, विष्णु, सदाशिव, अर्द्धांगी धारा॥
ॐ जय शिव ओंकारा...

एकानन चतुरानन पंचानन राजे।
हंसासन गरुड़ासन वृषवाहन साजे॥
ॐ जय शिव ओंकारा...

दो भुज चार चतुर्भुज दसभुज अति सोहे।
तीनों रूप निरखते त्रिभुवन जन मोहे॥
ॐ जय शिव ओंकारा...

अक्षमाला वनमाला मुण्डमाला धारी।
चंदन मृगमद सोहे भाले शशिधारी॥
ॐ जय शिव ओंकारा...

श्वेताम्बर पीताम्बर बाघम्बर अंगे।
सनकादिक गरुणादिक भूतादिक संगे॥
ॐ जय शिव ओंकारा...

कर के मध्य कमंडलु चक्र त्रिशूलधारी।
सुखकारी दुखहारी जगपालन कारी॥
ॐ जय शिव ओंकारा...

ब्रह्मा विष्णु सदाशिव जानत अविवेका।
प्रणवाक्षर के मध्ये ये तीनों एका॥
ॐ जय शिव ओंकारा...

काशी में विश्वनाथ विराजत नंदी ब्रह्मचारी।
नित उठ दर्शन पावत महिमा अति भारी॥
ॐ जय शिव ओंकारा...

त्रिगुणस्वामी जी की आरति जो कोई नर गावे।
कहत शिवानंद स्वामी मनवांछित फल पावे॥
ॐ जय शिव ओंकारा...''',
    lyricsHinglish: '''Om Jai Shiv Omkara, Swami Jai Shiv Omkara.
Brahma, Vishnu, Sadashiv, ardhangi dhara.
Om Jai Shiv Omkara...

Ekanan chaturanan panchanan raje.
Hansasana garudasana vrishavahan saje.
Om Jai Shiv Omkara...

Akshamala vanmala mundamala dhari.
Chandan mrigmad sohe bhale shashidhari.
Om Jai Shiv Omkara...

Kar ke madhya kamandalu chakra trishuldhari.
Sukhkari dukhhari jagpalan kari.
Om Jai Shiv Omkara...

Kashi mein Vishwanath virajat Nandi brahmachari.
Nit uth darshan pavat mahima ati bhari.
Om Jai Shiv Omkara...''',
  ),
  AartiItem(
    id: 'durga_aarti',
    titleHi: 'अम्बे तू है जगदम्बे काली',
    titleEn: 'Ambe Tu Hai Jagdambe Kali',
    deity: 'माँ दुर्गा / अम्बे',
    category: DevotionalCategory.aarti,
    accentColor: Color(0xFFEF5350),
    iconEmoji: '🌺',
    significance: 'नवरात्रि एवं देवी पूजन में माँ आदिशक्ति की कल्याणकारी आरती।',
    lyricsHi: '''अम्बे तू है जगदम्बे काली, जय दुर्गे खप्पर वाली,
तेरे ही गुण गायें भारती, ओ मैया हम सब उतारें तेरी आरती।

तेरे भक्त जनों पर माता भीड़ पड़ी है भारी,
दानव दल पर टूट पड़ो माँ करके सिंह सवारी।
सौ-सौ सिंहों से बलशाली, है अष्ट भुजाओं वाली,
दुष्टों को तू ही ललकारती, ओ मैया हम सब उतारें तेरी आरती॥

माँ-बेटे का है इस जग में बड़ा ही निर्मल नाता,
पूत कपूत सुने हैं पर ना माता सुनी कुमाता।
सब पे करुणा दर्शाने वाली, अमृत बरसाने वाली,
दुखियों के दुखड़े निवारती, ओ मैया हम सब उतारें तेरी आरती॥

नहीं मांगते धन और दौलत, न चांदी न सोना,
हम तो मांगें तेरे चरणों में छोटा सा एक कोना।
सबकी बिगड़ी बनाने वाली, लाज बचाने वाली,
सतियों के सत को संवारती, ओ मैया हम सब उतारें तेरी आरती॥''',
    lyricsHinglish: '''Ambe tu hai Jagdambe Kali, Jai Durge khappar wali,
Tere hi gun gayen Bharati, O Maiya hum sab utaren teri aarti.

Tere bhakt jano par Mata bheed padi hai bhari,
Danav dal par toot pado Maa karke singh sawari.
Sau-sau singhon se balshali, hai asht bhujaon wali,
Dushton ko tu hi lalkarti, O Maiya hum sab utaren teri aarti.

Maa-bete ka hai is jag mein bada hi nirmal nata,
Poot kapoot sune hain par na Mata suni kumata.
Sab pe karuna darshane wali, amrit barsane wali,
Dukhiyon ke dukhde nivarti, O Maiya hum sab utaren teri aarti.''',
  ),
  AartiItem(
    id: 'hanuman_aarti',
    titleHi: 'आरती कीजै हनुमान लला की',
    titleEn: 'Aarti Kije Hanuman Lala Ki',
    deity: 'श्री हनुमान जी',
    category: DevotionalCategory.aarti,
    accentColor: Color(0xFFFF5722),
    iconEmoji: '🚩',
    significance: 'मंगलवार, शनिवार एवं सुंदरकांड पाठ के बाद संकटमोचन हनुमान जी की आरती।',
    lyricsHi: '''आरती कीजै हनुमान लला की।
दुष्ट दलन रघुनाथ कला की॥

जाके बल से गिरिवर कांपे।
रोग दोष जाके निकट न झांपे॥
अंजनि पुत्र महा बलदाई।
संतन के प्रभु सदा सहाई॥
आरती कीजै हनुमान लला की...

दे बीरा रघुनाथ पठाए।
लंका जारि सिया सुधि लाए॥
लंका सो कोट समुद्र सी खाई।
जात पवनसुत बार न लाई॥
आरती कीजै हनुमान लला की...

लंका जारि असुर संहारे।
सियारामजी के काज संवारे॥
लक्ष्मण मूर्छित पड़े सकारे।
आनि संजीवन प्राण उबारे॥
आरती कीजै हनुमान लला की...

पैठि पाताल तोरि जम-कारे।
अहिरावण की भुजा उखारे॥
बाएं भुजा असुरदल मारे।
दाहिने भुजा संतजन तारे॥
आरती कीजै हनुमान लला की...

सुर नर मुनि आरती उतारें।
जय जय जय हनुमान उचारें॥
कंचन थार कपूर लौ छाई।
आरती करत अंजना माई॥
आरती कीजै हनुमान लला की...

जो हनुमानजी की आरती गावे।
बसि बैकुण्ठ परम पद पावे॥
आरती कीजै हनुमान लला की।
दुष्ट दलन रघुनाथ कला की॥''',
    lyricsHinglish: '''Aarti kije Hanuman lala ki.
Dusht dalan Raghunath kala ki.

Jake bal se girivar kampe.
Rog dosh jake nikat na jhampe.
Anjani putra maha baldai.
Santan ke prabhu sada sahai.
Aarti kije Hanuman lala ki...

De beera Raghunath pathaye.
Lanka jari Siya sudhi laye.
Lanka so kot samudra si khai.
Jaat Pawansut baar na lai.
Aarti kije Hanuman lala ki...

Jo Hanumanji ki aarti gave.
Basi Baikunth param pad pave.
Aarti kije Hanuman lala ki.''',
  ),
  AartiItem(
    id: 'ram_stuti',
    titleHi: 'श्री रामचन्द्र कृपालु भजुमन',
    titleEn: 'Shri Ramchandra Kripalu Bhajman',
    deity: 'प्रभु श्री राम',
    category: DevotionalCategory.aarti,
    accentColor: Color(0xFFFFB300),
    iconEmoji: '🏹',
    significance: 'गोस्वामी तुलसीदास रचित मर्यादा पुरुषोत्तम श्री राम की अत्यंत मधुर स्तुति।',
    lyricsHi: '''श्री रामचन्द्र कृपालु भजुमन हरण भवभय दारुणं।
नवकंज लोचन कंज मुख कर कंज पद कंजारुणं॥

कन्दर्प अगणित अमित छवि नव नील नीरद सुन्दरं।
पटपीत मानहुं तडित रुचि शुचि नौमि जनक सुतावरं॥

भजु दीनबन्धु दिनेश दानव दैत्य वंश निकन्दनं।
रघुनन्द आनन्द कन्द कोशल चन्द दशरथ नन्दनं॥

सिर मुकुट कुंडल तिलक चारु उदारु अङ्ग विभूषणं।
आजानु भुज शर चाप धर संग्राम जित खरदूषणं॥

इति वदति तुलसीदास शंकर शेष मुनि मन रंजनं।
मम हृदय कंज निवास कुरु कामादि खलदल गंजनं॥''',
    lyricsHinglish: '''Shri Ramchandra kripalu bhajman haran bhavbhay darunam.
Navkanj lochan kanj mukh kar kanj pad kanjarunam.

Kandarp aganit amit chhavi nav neel neerad sundaram.
Patpeet manahu tadit ruchi shuchi naumi Janak sutavaram.

Bhaju deenbandhu Dinesh danav daitya vansh nikandanam.
Raghunand anand kand Koshal chand Dasharath nandanam.

Iti vadati Tulsidas Shankar Shesh muni man ranjanam.
Mam hriday kanj nivas kuru kamadi khaladal ganjanam.''',
  ),
  AartiItem(
    id: 'kunj_bihari_aarti',
    titleHi: 'आरती कुंजबिहारी की',
    titleEn: 'Aarti Kunj Bihari Ki',
    deity: 'श्री कृष्ण कन्हैया',
    category: DevotionalCategory.aarti,
    accentColor: Color(0xFF7E57C2),
    iconEmoji: '🦚',
    significance: 'बांके बिहारी एवं श्री कृष्ण जन्माष्टमी पूजन की सुमधुर आरती।',
    lyricsHi: '''आरती कुंजबिहारी की, श्री गिरिधर कृष्ण मुरारी की।

गले में बैजंती माला, बजावै मुरली मधुर बाला।
श्रवण में कुण्डल झलकाला, नंद के आनंद नंदलाला।
गगन सम अंग कांति काली, राधिका चमक रही आली।
लतन में ठाढ़े बनमाली, भ्रमर सी अलक, कस्तूरी तिलक,
चंद्र सी झलक, ललित छवि श्यामा प्यारी की॥
आरती कुंजबिहारी की...

कनकमय मोर मुकुट बिलसै, देवता दरसन को तरसैं।
गगन सों सुमन रासि बरसै, बजे मुरचंग, मधुर मिरदंग,
ग्वालिनी संग, अतुल रति गोप कुमारी की॥
आरती कुंजबिहारी की...

जहां ते प्रकट भई गंगा, कलुष कलि हारिणी श्रीगंगा।
स्मरण ते होत मोह भंगा, बसी शिव सीस, जटा के बीच,
हरै अघ कीच, चरण छवि श्रीबनवारी की॥
आरती कुंजबिहारी की, श्री गिरिधर कृष्ण मुरारी की॥''',
    lyricsHinglish: '''Aarti Kunjbihari ki, Shri Giridhar Krishna Murari ki.

Gale mein baijanti mala, bajavai murli madhur bala.
Shravan mein kundal jhalkala, Nand ke anand Nandlala.
Gagan sam ang kanti kali, Radhika chamak rahi aali.
Aarti Kunjbihari ki...

Kanakmay mor mukut bilsai, devta darasan ko tarsai.
Gagan son suman rasi barsai, baje murchang, madhur mirdang.
Aarti Kunjbihari ki, Shri Giridhar Krishna Murari ki.''',
  ),
  AartiItem(
    id: 'lakshmi_aarti',
    titleHi: 'ॐ जय लक्ष्मी माता',
    titleEn: 'Om Jai Lakshmi Mata',
    deity: 'माँ लक्ष्मी',
    category: DevotionalCategory.aarti,
    accentColor: Color(0xFFFFA726),
    iconEmoji: '🪙',
    significance: 'दीपावली, शुक्रवार एवं सुख-समृद्धि के लिए माँ लक्ष्मी की आरती।',
    lyricsHi: '''ॐ जय लक्ष्मी माता, मैया जय लक्ष्मी माता।
तुमको निशदिन सेवत, हर विष्णु विधाता॥

उमा रमा ब्रह्माणी, तुम ही जग माता।
सूर्य चन्द्रमा ध्यावत, नारद ऋषि गाता॥
ॐ जय लक्ष्मी माता...

दुर्गा रूप निरंजनि, सुख सम्पत्ति दाता।
जो कोई तुमको ध्याता, ऋद्धि सिद्धि धन पाता॥
ॐ जय लक्ष्मी माता...

तुम पाताल निवासिनी, तुम ही शुभ दाता।
कर्म प्रभाव प्रकाशिनी, भव निधि की त्राता॥
ॐ जय लक्ष्मी माता...

जिस घर में तुम रहतीं, सब सद्गुण आता।
सब सम्भव हो जाता, मन नहीं घबराता॥
ॐ जय लक्ष्मी माता...

तुम बिन यज्ञ न होते, वस्त्र न कोई पाता।
खान-पान का वैभव, सब तुमसे आता॥
ॐ जय लक्ष्मी माता...

शुभ गुण मंदिर सुन्दर, क्षीरोदधि जाता।
रत्न चतुर्दश तुम बिन, कोई नहीं पाता॥
ॐ जय लक्ष्मी माता...''',
    lyricsHinglish: '''Om Jai Lakshmi Mata, Maiya Jai Lakshmi Mata.
Tumko nishdin sevat, Har Vishnu Vidhata.

Uma Rama Brahmani, tum hi jag mata.
Surya Chandrama dhyavat, Narad rishi gata.
Om Jai Lakshmi Mata...

Durga roop niranjani, sukh sampatti data.
Jo koi tumko dhyata, riddhi siddhi dhan pata.
Om Jai Lakshmi Mata...''',
  ),
  AartiItem(
    id: 'satyanarayan_aarti',
    titleHi: 'श्री सत्यनारायण जी की आरती',
    titleEn: 'Satyanarayan Bhagwan Aarti',
    deity: 'भगवान सत्यनारायण',
    category: DevotionalCategory.aarti,
    accentColor: Color(0xFFFFD54F),
    iconEmoji: '✨',
    significance: 'पूर्णिमा एवं गृह पूजा में श्री सत्यनारायण कथा के उपरांत गाई जाने वाली आरती।',
    lyricsHi: '''जय लक्ष्मी रमणा, श्री जय लक्ष्मी रमणा।
सत्यनारायण स्वामी, जन पातक हरणा॥

रत्न जटित सिंहासन, अद्भुत छवि राजे।
नारद करत निराजन, घंटा ध्वनि बाजे॥
जय लक्ष्मी रमणा...

प्रगट भये कलि कारण, द्विज को दरस दियो।
बूढ़े ब्राह्मण बनकर, कंचन महल कियो॥
जय लक्ष्मी रमणा...

दुर्बल भील कठारो, इन पर कृपा करी।
चन्द्रचूड़ इक राजा, तिनकी विपत हरी॥
जय लक्ष्मी रमणा...

वैश्य मनोरथ पायो, श्रद्धा तज दीन्ही।
सो फल भोग्यो प्रभुजी, फिर स्तुति कीन्ही॥
जय लक्ष्मी रमणा...

भाव भक्ति के कारण, छिन-छिन रूप धर्यो।
श्रद्धा धारण कीन्ही, तिनको काज सर्यो॥
जय लक्ष्मी रमणा...

ग्वाल बाल संग राजा, बन में भक्ति करी।
मनवांछित फल दीन्हो, दीनदयाल हरी॥
जय लक्ष्मी रमणा...''',
    lyricsHinglish: '''Jai Lakshmi Ramana, Shri Jai Lakshmi Ramana.
Satyanarayan Swami, jan patak harana.

Ratna jatit sinhasan, adbhut chhavi raje.
Narad karat nirajan, ghanta dhwani baje.
Jai Lakshmi Ramana...''',
  ),
  AartiItem(
    id: 'saraswati_aarti',
    titleHi: 'माँ सरस्वती की आरती',
    titleEn: 'Jai Saraswati Mata',
    deity: 'माँ सरस्वती',
    category: DevotionalCategory.aarti,
    accentColor: Color(0xFF4DD0E1),
    iconEmoji: '🪕',
    significance: 'विद्या, बुद्धि, वाणी एवं संगीत की अधिष्ठात्री माँ शारदा की आरती।',
    lyricsHi: '''जय सरस्वती माता, मैया जय सरस्वती माता।
सद्गुण वैभव शालिनी, त्रिभुवन विख्याता॥

चन्द्रवदनि पद्मासिनी, द्युति मंगलकारी।
सोहे शुभ हंस सवारी, अतुल तेजधारी॥
जय सरस्वती माता...

बाएं कर में वीणा, दाएं कर माला।
शीश मुकुट मणि सोहे, गल मोतियन माला॥
जय सरस्वती माता...

देवी शरण जो आएं, उनका उद्धार किया।
पैठी मंथरा दासी, रावण संहार किया॥
जय सरस्वती माता...

विद्या ज्ञान प्रदायिनी, ज्ञान प्रकाश भरो।
मोह अज्ञान तिमिर का, जग से नाश करो॥
जय सरस्वती माता...''',
    lyricsHinglish: '''Jai Saraswati Mata, Maiya Jai Saraswati Mata.
Sadgun vaibhav shalini, tribhuvan vikhyata.

Chandravadani padmasini, dyuti mangalkari.
Sohe shubh hans sawari, atul tejdhari.
Jai Saraswati Mata...''',
  ),
  AartiItem(
    id: 'ganga_aarti',
    titleHi: 'गंगा मैया की आरती',
    titleEn: 'Om Jai Gange Mata',
    deity: 'माँ गंगा',
    category: DevotionalCategory.aarti,
    accentColor: Color(0xFF26C6DA),
    iconEmoji: '🌊',
    significance: 'पापनाशिनी मोक्षदायिनी माँ गंगा की सायंकालीन पावन आरती।',
    lyricsHi: '''ॐ जय गंगे माता, मैया जय गंगे माता।
जो नर तुमको ध्याता, मनवांछित फल पाता॥

चन्द्र सी जोत तुम्हारी, जल निर्मल आता।
शरण पड़े जो तेरी, सो नर तर जाता॥
ॐ जय गंगे माता...

पुत्र सगर के तारे, सब जग को ज्ञाता।
कृपा दृष्टि तुम्हारी, त्रिभुवन सुख दाता॥
ॐ जय गंगे माता...

एक ही बार जो तेरी, शरण गति आता।
यम की त्रास मिटा कर, परम गति पाता॥
ॐ जय गंगे माता...''',
    lyricsHinglish: '''Om Jai Gange Mata, Maiya Jai Gange Mata.
Jo nar tumko dhyata, manvanchhit phal pata.

Chandra si jot tumhari, jal nirmal aata.
Sharan pade jo teri, so nar tar jata.
Om Jai Gange Mata...''',
  ),
  AartiItem(
    id: 'hanuman_chalisa',
    titleHi: 'श्री हनुमान चालीसा (सम्पूर्ण)',
    titleEn: 'Shri Hanuman Chalisa (Complete)',
    deity: 'श्री हनुमान जी',
    category: DevotionalCategory.chalisa,
    accentColor: Color(0xFFFF6E40),
    iconEmoji: '📖',
    significance: 'गोस्वामी तुलसीदास द्वारा रचित सम्पूर्ण 40 चौपाई श्री हनुमान चालीसा।',
    lyricsHi: '''दोहा:
श्रीगुरु चरन सरोज रज, निज मनु मुकुरु सुधारि।
बरनउँ रघुबर बिमल जसु, जो दायकु फल चारि॥
बुद्धिहीन तनु जानिके, सुमिरौं पवन-कुमार।
बल बुद्धि बिद्या देहु मोहिं, हरहु कलेस बिकार॥

चौपाई:
जय हनुमान ज्ञान गुन सागर। जय कपीस तिहुँ लोक उजागर॥
राम दूत अतुलित बल धामा। अंजनि-पुत्र पवनसुत नामा॥
महाबीर बिक्रम बजरंगी। कुमति निवार सुमति के संगी॥
कंचन बरन बिराज सुबेसा। कानन कुण्डल कुंचित केसा॥
हाथ बज्र औ ध्वजा बिराजै। काँधे मूँज जनेऊ साजै॥
संकर सुवन केसरीनंदन। तेज प्रताप महा जग बन्दन॥
बिद्यावान गुनी अति चातुर। राम काज करिबे को आतुर॥
प्रभु चरित्र सुनिबे को रसिया। राम लखन सीता मन बसिया॥
सूक्ष्म रूप धरि सियहिं दिखावा। बिकट रूप धरि लंक जरावा॥
भीम रूप धरि असुर सँहारे। रामचन्द्र के काज सँवारे॥
लाय सजीवन लखन जियाये। श्रीरघुबीर हरषि उर लाये॥
रघुपति कीन्ही बहुत बड़ाई। तुम मम प्रिय भरतहि सम भाई॥
सहस बदन तुम्हरो जस गावैं। अस कहि श्रीपति कण्ठ लगावैं॥
सनकादिक ब्रह्मादि मुनीसा। नारद सारद सहित अहीसा॥
जम कुबेर दिगपाल जहाँ ते। कबि कोबिद कहि सके कहाँ ते॥
तुम उपकार सुग्रीवहिं कीन्हा। राम मिलाय राज पद दीन्हा॥
तुम्हरो मंत्र बिभीषन माना। लंकेस्वर भए सब जग जाना॥
जुग सहस्र जोजन पर भानू। लील्यो ताहि मधुर फल जानू॥
प्रभु मुद्रिका मेलि मुख माहीं। जलधि लाँघि गये अचरज नाहीं॥
दुर्गम काज जगत के जेते। सुगम अनुग्रह तुम्हरे तेते॥
राम दुआरे तुम रखवारे। होत न आज्ञा बिनु पैसारे॥
सब सुख लहै तुम्हारी सरना। तुम रक्षक काहू को डर ना॥
आपन तेज सम्हारो आपै। तीनों लोक हाँक तें काँपै॥
भूत पिसाच निकट नहिं आवै। महाबीर जब नाम सुनावै॥
नासै रोग हरै सब पीरा। जपत निरंतर हनुमत बीरा॥
संकट तें हनुमान छुड़ावै। मन क्रम बचन ध्यान जो लावै॥
सब पर राम तपस्वी राजा। तिन के काज सकल तुम साजा॥
और मनोरथ जो कोई लावै। सोइ अमित जीवन फल पावै॥
चारों जुग परताप तुम्हारा। है परसिद्ध जगत उजियारा॥
साधु संत के तुम रखवारे। असुर निकंदन राम दुलारे॥
अष्ट सिद्धि नौ निधि के दाता। अस बर दीन जानकी माता॥
राम रसायन तुम्हरे पासा। सदा रहो रघुपति के दासा॥
तुम्हरे भजन राम को पावै। जनम जनम के दुख बिसरावै॥
अन्त काल रघुबर पुर जाई। जहाँ जन्म हरि-भक्त कहाई॥
और देवता चित्त न धरई। हनुमत सेइ सर्ब सुख करई॥
संकट कटै मिटै सब पीरा। जो सुमिरै हनुमत बलबीरा॥
जै जै जै हनुमान गोसाईं। कृपा करहु गुरुदेव की नाईं॥
जो सत बार पाठ कर कोई। छूटहि बंदि महा सुख होई॥
जो यह पढ़ै हनुमान चालीसा। होय सिद्धि साखी गौरीसा॥
तुलसीदास सदा हरि चेरा। कीजै नाथ हृदय महँ डेरा॥

दोहा:
पवनतनय संकट हरन, मंगल मूरति रूप।
राम लखन सीता सहित, हृदय बसहु सुर भूप॥''',
    lyricsHinglish: '''Doha:
Shri Guru charan saroj raj, nij manu mukuru sudhari.
Barnau Raghubar bimal jasu, jo dayaku phal chari.
Buddhihin tanu janike, sumirau Pawan-Kumar.
Bal buddhi bidya dehu mohi, harahu kales bikaar.

Chaupai:
Jai Hanuman gyan gun sagar. Jai Kapis tihun lok ujagar.
Ram doot atulit bal dhama. Anjani-putra Pawansut nama.
Mahabir bikram Bajrangi. Kumati niwar sumati ke sangi...
(Complete 40 Chaupais in Hindi tab above)''',
  ),
  AartiItem(
    id: 'mahamrityunjaya_gayatri',
    titleHi: 'महामृत्युंजय, गायत्री व शांति मंत्र',
    titleEn: 'Mahamrityunjaya, Gayatri & Shanti Mantras',
    deity: 'वैदिक मंत्र संग्रह',
    category: DevotionalCategory.mantraStotra,
    accentColor: Color(0xFFAB47BC),
    iconEmoji: '🕉️',
    significance: 'आरोग्य, दीर्घायु (नानी जी के शीघ्र स्वास्थ्य लाभ हेतु), बुद्धि व विश्व शांति के प्रमुख वैदिक मंत्र।',
    lyricsHi: '''१. श्री महामृत्युंजय मंत्र (आरोग्य व दीर्घायु हेतु):
ॐ त्र्यम्बकं यजामहे सुगन्धिं पुष्टिवर्धनम्।
उर्वारुकमिव बन्धनान्मृत्योर्मुक्षीय माऽमृतात्॥

२. श्री गायत्री मंत्र:
ॐ भूर्भुवः स्वः तत्सवितुर्वरेण्यं।
भर्गो देवस्य धीमहि धियो यो नः प्रचोदयात्॥

३. स्वस्तिवाचन / मंगल कामना मंत्र:
ॐ स्वस्ति न इन्द्रो वृद्धश्रवाः स्वस्ति नः पूषा विश्ववेदाः।
स्वस्ति नस्तार्क्ष्यो अरिष्टनेमिः स्वस्ति नो बृहस्पतिर्दधातु॥

४. शांति पाठ:
ॐ द्यौः शान्तिरन्तरिक्षं शान्तिः पृथिवी शान्तिरापः शान्तिरोषधयः शान्तिः।
वनस्पतयः शान्तिर्विश्वेदेवाः शान्तिर्ब्रह्म शान्तिः सर्वं शान्तिः शान्तिरेव शान्तिः सा मा शान्तिरेधि॥
ॐ शान्तिः शान्तिः शान्तिः॥

५. नित्य स्तुति:
त्वमेव माता च पिता त्वमेव, त्वमेव बन्धुश्च सखा त्वमेव।
त्वमेव विद्या द्रविणं त्वमेव, त्वमेव सर्वं मम देव देव॥''',
    lyricsHinglish: '''1. Mahamrityunjaya Mantra (For Health & Longevity):
Om Tryambakam Yajamahe Sugandhim Pushtivardhanam,
Urvarukamiva Bandhanan Mrityor Mukshiya Maamritat.

2. Gayatri Mantra:
Om Bhur Bhuvah Svah Tat Savitur Varenyam,
Bhargo Devasya Dhimahi Dhiyo Yo Nah Prachodayat.

3. Shanti Path:
Om Dyauh Shantir Antariksham Shantih Prithivi Shantir Apah Shantih...
Om Shantih Shantih Shantih.''',
  ),
];
