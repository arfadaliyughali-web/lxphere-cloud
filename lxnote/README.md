# LXNOTE — by LXPHERE Technology

LXNOTE is an AI-powered lecture and meeting companion designed first for university students.

## Current starter build
- Responsive student dashboard.
- Navigation for overview, recording, lectures, notes, AI tutor and courses.
- Browser microphone recording using MediaRecorder.
- Audio upload and local playback.
- Recording download.
- Integration placeholders for Google Meet, Zoom and Microsoft Teams.

## Current limitations
This is the first frontend foundation, not a complete Otter.ai replacement yet.
- Browser recordings are local to the current browser session until downloaded; there is no cloud persistence yet.
- Audio is not transcribed yet.
- AI summaries, tutor chat and speaker diarization are not connected yet.
- Google Meet recording and video/screenshot capture are not connected. Meet APIs provide specific authorised meeting artifacts and do not grant arbitrary live capture of every participant's video.
- Browser microphone recording does not automatically capture Google Meet internal audio. A consent-based desktop companion or supported meeting integration may be needed for reliable system-audio capture.

## Planned secure architecture
1. Web client.
2. Supabase Auth and Postgres for student accounts, courses and lecture metadata.
3. Supabase Storage for private audio and generated documents.
4. Supabase Edge Functions as the server-side AI gateway.
5. Provider adapters for Gemini, Groq, OpenRouter and optional speech services.
6. Transcription pipeline with timestamps and speaker diarization.
7. AI pipeline for summaries, structured notes, questions, action items and study quizzes.
8. Google OAuth and Google Meet API integration where supported and authorised.
9. Desktop companion for supported system-audio and screen capture, with visible recording state and consent controls.

## API key security
Never put provider API keys in index.html, app.js, any public GitHub file, or browser local storage. Add keys only as server-side secrets in Supabase Edge Functions. The browser should call our own authenticated backend, not provider APIs directly.

Suggested server-side secret names (add only when each provider is selected):
- GEMINI_API_KEY
- GROQ_API_KEY
- OPENROUTER_API_KEY
- DEEPGRAM_API_KEY
- ASSEMBLYAI_API_KEY

Do not create or commit a .env file containing real credentials. A .env.example may contain placeholder names only.

## First development milestones
- [x] Create the first responsive interface.
- [x] Add local browser microphone recording and audio upload.
- [ ] Add Supabase authentication and private cloud storage.
- [ ] Add secure server-side provider configuration.
- [ ] Add transcription and timestamps.
- [ ] Add AI notes and lecture Q&A.
- [ ] Add Google Meet integration after OAuth and API scope review.
- [ ] Add consent-based visual capture and slide extraction.
- [ ] Add Android and desktop companion clients.

## Repository location
This starter is kept in the lxnote folder of the LXPHERE Cloud repository so it does not replace the existing Cloud homepage or account pages.
