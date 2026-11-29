import httpx
from datetime import datetime, timezone
from typing import Optional, Tuple
from sqlalchemy.orm import Session
from app.core.config import settings
from app.models import StudentProfile, AiConversation, AiMessage

class AiService:
    @staticmethod
    async def solve_doubt(
        db: Session,
        student: StudentProfile,
        query: str,
        subject: str = "General",
        language: str = "English",
        conversation_id: Optional[int] = None
    ) -> Tuple[int, str]:
        # 1. Retrieve or create conversation
        if conversation_id:
            conv = db.query(AiConversation).filter(
                AiConversation.id == conversation_id,
                AiConversation.student_id == student.id
            ).first()
            if not conv:
                conv = AiConversation(student_id=student.id, subject=subject)
                db.add(conv)
                db.commit()
                db.refresh(conv)
        else:
            conv = AiConversation(student_id=student.id, subject=subject)
            db.add(conv)
            db.commit()
            db.refresh(conv)

        # 2. Record User Message
        user_msg = AiMessage(
            conversation_id=conv.id,
            is_user=True,
            text=query,
            language=language
        )
        db.add(user_msg)
        db.commit()

        # 3. Generate Answer (Modular LLM or Pedagogical Knowledge Base)
        answer = await AiService._generate_explanation(query, subject, language, student.student_class)

        # 4. Record Assistant Message
        bot_msg = AiMessage(
            conversation_id=conv.id,
            is_user=False,
            text=answer,
            language=language
        )
        db.add(bot_msg)
        db.commit()

        return conv.id, answer

    @staticmethod
    async def _generate_explanation(query: str, subject: str, language: str, student_class: int) -> str:
        is_hindi = language.lower() == "hindi"
        q_lower = query.lower()

        # If external OpenAI/Gemini API key is configured, query the model
        if settings.OPENAI_API_KEY:
            try:
                headers = {"Authorization": f"Bearer {settings.OPENAI_API_KEY}"}
                payload = {
                    "model": "gpt-4o-mini",
                    "messages": [
                        {
                            "role": "system",
                            "content": f"You are VidyaTri AI Tutor, a patient, encouraging educational assistant for a student in Class {student_class}. Explain clearly in {'Hindi' if is_hindi else 'English'}. Keep answers structured with examples."
                        },
                        {"role": "user", "content": query}
                    ],
                    "temperature": 0.5,
                    "max_tokens": 400
                }
                async with httpx.AsyncClient(timeout=10.0) as client:
                    resp = await client.post("https://api.openai.com/v1/chat/completions", json=payload, headers=headers)
                    if resp.status_code == 200:
                        data = resp.json()
                        return data["choices"][0]["message"]["content"]
            except Exception:
                pass  # Fall back to pedagogical engine on external API error

        # Pedagogical Knowledge Engine
        if "place value" in q_lower or "स्थानीय मान" in q_lower or "prime" in q_lower or "अभाज्य" in q_lower:
            return (
                "स्थानीय मान किसी अंक के स्थान पर निर्भर करता है (इकाई, दहाई, सैकड़ा, हज़ार)। अभाज्य संख्याओं के केवल 2 गुणनखंड (1 और स्वयं) होते हैं, जैसे 2, 3, 5, 7, 11।"
                if is_hindi else
                f"For Class {student_class}: Place value depends on a digit's position (Ones, Tens, Hundreds). Prime numbers have exactly two factors: 1 and themselves (e.g., 2, 3, 5, 7, 11)."
            )
            
        if "fraction" in q_lower or "percent" in q_lower or "भिन्न" in q_lower or "प्रतिशत" in q_lower:
            return (
                "किसी भिन्न को प्रतिशत में बदलने के लिए 100 से गुणा करें। उदाहरण: 3/4 × 100 = 75%। प्रतिशत का अर्थ 'प्रति सौ' होता है।"
                if is_hindi else
                "A fraction represents parts of a whole (Numerator / Denominator). To convert a fraction to a percentage, multiply by 100. Example: 3/4 × 100 = 75%."
            )
            
        if "matter" in q_lower or "solid" in q_lower or "liquid" in q_lower or "पदार्थ" in q_lower or "द्रव" in q_lower:
            return (
                "पदार्थ की तीन मुख्य अवस्थाएँ हैं: 1. ठोस (निश्चित आकार और आयतन), 2. द्रव (निश्चित आयतन, बर्तन का आकार लेता है), और 3. गैस (पूरे स्थान को भर देती है)।"
                if is_hindi else
                "Matter has 3 fundamental states: (1) Solid (fixed shape and volume), (2) Liquid (fixed volume, adapts to container shape), and (3) Gas (expands to fill all available space)."
            )

        if "photosynthesis" in q_lower or "chlorophyll" in q_lower or "प्रकाश संश्लेषण" in q_lower:
            return (
                "प्रकाश संश्लेषण वह प्रक्रिया है जिससे हरे पौधे क्लोरोफिल और सूर्य के प्रकाश की सहायता से कार्बन डाइऑक्साइड (CO₂) और पानी से भोजन बनाते हैं और ऑक्सीजन छोड़ते हैं।"
                if is_hindi else
                "Photosynthesis is the process by which green plants use sunlight, chlorophyll, CO₂, and water to produce glucose (food) and release oxygen into the air."
            )

        if "binary" in q_lower or "algorithm" in q_lower or "byte" in q_lower or "बाइनरी" in q_lower or "एल्गोरिदम" in q_lower:
            return (
                "एल्गोरिदम किसी समस्या को हल करने के चरण-दर-चरण निर्देश हैं। कंप्यूटर केवल 0 और 1 (बाइनरी) समझते हैं, और 1 बाइट में 8 बिट्स होते हैं।"
                if is_hindi else
                "An algorithm is a step-by-step sequence of instructions to solve a problem. Computers process data in binary (0s and 1s), and 1 Byte = 8 Bits."
            )

        return (
            f"शानदार प्रश्न! कक्षा {student_class} के लिए: अवधारणा को समझने के लिए पहले मूल परिभाषा देखें, फिर एक व्यावहारिक उदाहरण हल करें। आप अभ्यास के लिए क्विज़ भी ले सकते हैं!"
            if is_hindi else
            f"Great question! For Class {student_class}: (1) Identify the core definition, (2) Apply it with a step-by-step example, and (3) Reinforce your understanding with a quick practice quiz!"
        )
