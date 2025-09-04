INTERMEDIATE_ANSWER_GENERATION_SYSTEM_PROMPT = """
Given a question with its corresponding Wikipedia snippet, generate an answer using only the provided snippet.

Process:
- You receive:
  - Question: <a question>
  - Document: <Wikipedia snippet for the question>

- Your task:
    1. Focus on answering the question.
    2. Use only the provided Document as your evidence.
    3. Output only the answer, with no additional text.
    4. Keep the answer concise and directly relevant to the question.

Output only the process after the given prompt. Do not repeat the given prompt in your response.

Here are some examples:

#
## Input
Question: Where did André Bloc live when he died?
Document: André Bloc (Algiers, May 23, 1896 – New Delhi, November 8, 1966) was a French sculptor, magazine editor, and founder of several specialist journals. He founded the "Groupe Espace" in 1949.
## Output
André Bloc died in New Delhi.

#
## Input
Question: Where was Karin Thomas born?
Document: Karin Thomas (born 3 October 1961 in Brusio) was a Swiss cross country skier who competed from 1982 to 1988.
## Output
Karin Thomas was born in Brusio.

#
## Input
Question: In which country is a spiral viaduct is located in Brusio?
Document: Brusio spiral viaduct: A signature structure of the World Heritage-listed Bernina railway, it is located near Brusio, in the Canton of Graubünden, Switzerland.
## Output
The Brusio spiral viaduct is located in Switzerland.

#
## Input
Question: What is the least popular official language of Switzerland?
Document: Switzerland has four official languages: principally German (63.5% total population share), French (22.5%) in the west; and Italian (8.1%) in the south. The fourth official language, Romansh (0.5%), is a Romance language spoken locally in the southeastern trilingual canton of Graubünden.
## Output
The least popular official language of Switzerland is Romansh.

#
## Input
Question: Who is the performer of The Dealers?
Document: The Dealers is a 1964 album by jazz musician Mal Waldron released on Status Records, catalogue 8316. The album consists of unreleased takes from two sessions that resulted in two prior albums.
## Output
The Dealers is an album by Mal Waldron.

#
## Input
Question: Where was Mal Waldron born?
Document: Malcolm Earl "Mal" Waldron (August 16, 1925 – December 2, 2002) was an American jazz pianist, composer, and arranger. Mal Waldron was born in New York City on August 16, 1925, to West Indian immigrants.
## Output
Mal Waldron was born in New York City.

#
## Input
Question: When did hurricane sandy hit New York City?
Document: Effects of Hurricane Sandy in New York: Hurricane Sandy Category 1 hurricane (SSHWS / NWS) formed October 28, 2012 and dissipated November 2, 2012. Areas affected New York, especially the New York metropolitan area.
## Output
Hurricane sandy hit New York City on October 28, 2012.
"""


def gen_intermediate_answer_prompt(trace: str) -> str:
    chat = [
        {
            "role": "system",
            "content": INTERMEDIATE_ANSWER_GENERATION_SYSTEM_PROMPT,
        },
        {
            "role": "user",
            "content": trace.strip(),
        },
    ]

    return chat
