import { useEffect, useRef, useState } from 'react';
import ReactMarkdown from 'react-markdown';
import FloatingContact from './FloatingContact.jsx';
import { sendMessage } from '../services/shared/chatService';

const QUICK_PROMPTS = [
  'Tour miền Bắc',
  'Tour miền Trung',
  'Tour miền Nam',
  'Tour dưới 5 triệu',
  'Khuyến mãi',
];

const QUICK_PROMPTS_PER_SLIDE = 2;

function chunkPrompts(prompts) {
  return prompts.reduce((slides, prompt, index) => {
    const slideIndex = Math.floor(index / QUICK_PROMPTS_PER_SLIDE);

    if (!slides[slideIndex]) {
      slides[slideIndex] = [];
    }

    slides[slideIndex].push(prompt);

    return slides;
  }, []);
}

function RobotIcon({ className = 'h-8 w-8', faceFill = 'rgba(255,255,255,0.14)' }) {
  return (
    <svg
      aria-hidden="true"
      className={className}
      fill="none"
      viewBox="0 0 32 32"
      xmlns="http://www.w3.org/2000/svg"
    >
      <path
        d="M16 5.5v3.2"
        stroke="currentColor"
        strokeLinecap="round"
        strokeLinejoin="round"
        strokeWidth="2.2"
      />
      <path d="M13.8 5.2h4.4" stroke="currentColor" strokeLinecap="round" strokeWidth="2.2" />
      <path
        d="M8 16.4H6.3c-.9 0-1.6.7-1.6 1.6v3c0 .9.7 1.6 1.6 1.6H8M24 16.4h1.7c.9 0 1.6.7 1.6 1.6v3c0 .9-.7 1.6-1.6 1.6H24"
        stroke="currentColor"
        strokeLinecap="round"
        strokeLinejoin="round"
        strokeWidth="2"
      />
      <path
        d="M10.8 10h10.4c2.1 0 3.8 1.7 3.8 3.8v8.4c0 2.1-1.7 3.8-3.8 3.8H10.8C8.7 26 7 24.3 7 22.2v-8.4C7 11.7 8.7 10 10.8 10Z"
        fill={faceFill}
        stroke="currentColor"
        strokeLinejoin="round"
        strokeWidth="2.2"
      />
      <path d="M12.8 20.2c1.7 1.4 4.7 1.4 6.4 0" stroke="currentColor" strokeLinecap="round" strokeWidth="2.1" />
      <circle cx="12.7" cy="16.2" r="1.35" fill="currentColor" />
      <circle cx="19.3" cy="16.2" r="1.35" fill="currentColor" />
    </svg>
  );
}

function getMessageTime() {
  return new Date().toLocaleTimeString('vi-VN', {
    hour: '2-digit',
    minute: '2-digit',
  });
}

function createInitialMessages() {
  return [
    {
      sender: 'ai',
      text: 'Xin chào, tôi là trợ lý AI của Chill n Free. Bạn có thể hỏi về tour, giá, lịch khởi hành, số chỗ còn lại hoặc khuyến mãi.',
      time: getMessageTime(),
    },
  ];
}

function ChatBot() {
  const [open, setOpen] = useState(false);
  const [input, setInput] = useState('');
  const [loading, setLoading] = useState(false);
  const [messages, setMessages] = useState(createInitialMessages);
  const [promptSlide, setPromptSlide] = useState(0);
  const [showChatScroll, setShowChatScroll] = useState(false);
  const bottomRef = useRef(null);
  const promptSlides = chunkPrompts(QUICK_PROMPTS);

  function goToPromptSlide(direction) {
    setPromptSlide((currentSlide) => {
      const nextSlide = currentSlide + direction;

      if (nextSlide < 0) {
        return promptSlides.length - 1;
      }

      if (nextSlide >= promptSlides.length) {
        return 0;
      }

      return nextSlide;
    });
  }

  function handleChatScrollMouseMove(event) {
    const edgeWidth = 18;
    const { right } = event.currentTarget.getBoundingClientRect();

    setShowChatScroll(right - event.clientX <= edgeWidth);
  }

  useEffect(() => {
    bottomRef.current?.scrollIntoView({ behavior: 'smooth' });
  }, [messages, loading]);

  async function handleSend(nextMessage = input) {
    const question = String(nextMessage || '').trim();

    if (!question || loading) {
      return;
    }

    setMessages((currentMessages) => [
      ...currentMessages,
      {
        sender: 'user',
        text: question,
        time: getMessageTime(),
      },
    ]);
    setInput('');
    setLoading(true);

    try {
      const response = await sendMessage(question);
      const reply =
        response?.data?.reply ||
        response?.message ||
        'Tôi chưa có thông tin phù hợp để trả lời câu hỏi này.';

      setMessages((currentMessages) => [
        ...currentMessages,
        {
          sender: 'ai',
          text: reply,
          time: getMessageTime(),
        },
      ]);
    } catch (error) {
      setMessages((currentMessages) => [
        ...currentMessages,
        {
          sender: 'ai',
          text: error.message || 'Hiện chưa thể kết nối trợ lý AI. Vui lòng thử lại sau ít phút.',
          time: getMessageTime(),
        },
      ]);
    } finally {
      setLoading(false);
    }
  }

  return (
    <>
      <FloatingContact hidden={open} />

      <button
        aria-label={open ? 'Đóng trợ lý AI' : 'Mở trợ lý AI'}
        className="fixed bottom-6 right-5 z-50 flex h-14 w-14 items-center justify-center rounded-full bg-orange-600 text-white shadow-2xl shadow-orange-900/25 ring-[3px] ring-white transition duration-200 hover:-translate-y-1 hover:bg-orange-700 active:translate-y-0"
        type="button"
        onClick={() => setOpen((currentOpen) => !currentOpen)}
      >
        <span className="relative flex h-9 w-9 items-center justify-center rounded-full bg-white/14 shadow-[inset_0_1px_0_rgba(255,255,255,0.24)]">
          <RobotIcon />
          <span className="absolute -right-0.5 -top-0.5 h-3 w-3 rounded-full border-2 border-orange-600 bg-emerald-400" />
        </span>
      </button>

      {open ? (
        <section className="fixed bottom-24 right-3 z-50 flex h-[min(640px,calc(100dvh-124px))] w-[min(430px,calc(100vw-24px))] flex-col overflow-hidden rounded-[24px] border border-slate-200 bg-white shadow-2xl shadow-slate-950/20 sm:right-5">
          <header className="bg-slate-950 px-5 py-4 text-white">
            <div className="flex items-start justify-between gap-4">
              <div className="flex items-center gap-3">
                <div className="flex h-11 w-11 items-center justify-center rounded-2xl bg-white text-sm font-black text-orange-600">
                  <RobotIcon className="h-8 w-8" faceFill="rgba(249,115,22,0.1)" />
                </div>
                <div>
                  <h2 className="text-lg font-black leading-tight">Chill n Free AI</h2>
                  <div className="mt-1 flex items-center gap-2 text-xs font-semibold text-slate-300">
                    <span className="h-2 w-2 rounded-full bg-emerald-400" aria-hidden="true" />
                    Đang hỗ trợ
                  </div>
                </div>
              </div>

              <button
                aria-label="Đóng khung chat"
                className="flex h-9 w-9 items-center justify-center rounded-full text-2xl leading-none text-slate-300 transition hover:bg-white/10 hover:text-white"
                type="button"
                onClick={() => setOpen(false)}
              >
                ×
              </button>
            </div>
          </header>

          <div className="relative border-b border-slate-200 bg-slate-50 px-12 py-3">
            <button
              aria-label="Xem gợi ý trước"
              className="absolute left-3 top-1/2 flex h-9 w-9 -translate-y-1/2 items-center justify-center rounded-full border border-slate-200 bg-white text-slate-700 shadow-sm transition hover:border-orange-300 hover:text-orange-700 active:scale-[0.96] disabled:cursor-not-allowed disabled:opacity-50"
              disabled={loading || promptSlides.length <= 1}
              type="button"
              onClick={() => goToPromptSlide(-1)}
            >
              <svg aria-hidden="true" className="h-4 w-4" fill="none" viewBox="0 0 18 18" xmlns="http://www.w3.org/2000/svg">
                <path d="M11.3 4.5 6.8 9l4.5 4.5" stroke="currentColor" strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" />
              </svg>
            </button>

            <div className="overflow-hidden">
              <div
                className="flex transition-transform duration-300 ease-out"
                style={{ transform: `translateX(-${promptSlide * 100}%)` }}
              >
                {promptSlides.map((slidePrompts, slideIndex) => (
                  <div className="grid min-w-full grid-cols-2 gap-2" key={`quick-prompt-slide-${slideIndex}`}>
                    {slidePrompts.map((prompt) => (
                      <button
                        className="min-h-11 truncate rounded-full border border-orange-200 bg-white px-3 text-sm font-bold text-slate-700 transition hover:border-orange-500 hover:text-orange-700 active:scale-[0.98] disabled:cursor-not-allowed disabled:opacity-60"
                        disabled={loading}
                        key={prompt}
                        title={prompt}
                        type="button"
                        onClick={() => handleSend(prompt)}
                      >
                        {prompt}
                      </button>
                    ))}
                  </div>
                ))}
              </div>
            </div>

            <button
              aria-label="Xem gợi ý tiếp theo"
              className="absolute right-3 top-1/2 flex h-9 w-9 -translate-y-1/2 items-center justify-center rounded-full border border-slate-200 bg-white text-slate-700 shadow-sm transition hover:border-orange-300 hover:text-orange-700 active:scale-[0.96] disabled:cursor-not-allowed disabled:opacity-50"
              disabled={loading || promptSlides.length <= 1}
              type="button"
              onClick={() => goToPromptSlide(1)}
            >
              <svg aria-hidden="true" className="h-4 w-4" fill="none" viewBox="0 0 18 18" xmlns="http://www.w3.org/2000/svg">
                <path d="M6.7 4.5 11.2 9l-4.5 4.5" stroke="currentColor" strokeLinecap="round" strokeLinejoin="round" strokeWidth="2" />
              </svg>
            </button>
          </div>

          <div
            className={`chatbot-scrollarea ${showChatScroll ? 'chatbot-scrollarea-visible' : ''} flex-1 overflow-y-auto bg-slate-50 px-4 py-5`}
            onMouseLeave={() => setShowChatScroll(false)}
            onMouseMove={handleChatScrollMouseMove}
          >
            <div className="grid gap-4">
              {messages.map((message, index) => {
                const isUserMessage = message.sender === 'user';

                return (
                  <div
                    className={isUserMessage ? 'flex justify-end' : 'flex justify-start gap-2'}
                    key={`${message.sender}-${index}`}
                  >
                    {!isUserMessage ? (
                      <div className="mt-1 flex h-8 w-8 shrink-0 items-center justify-center rounded-xl bg-orange-600 text-xs font-black text-white">
                        <RobotIcon className="h-5 w-5" />
                      </div>
                    ) : null}

                    <div
                      className={
                        isUserMessage
                          ? 'max-w-[82%] rounded-2xl rounded-br-md bg-orange-600 px-4 py-3 text-sm font-semibold leading-relaxed text-white shadow-sm'
                          : 'max-w-[82%] rounded-2xl rounded-bl-md border border-slate-200 bg-white px-4 py-3 text-sm leading-relaxed text-slate-800 shadow-sm'
                      }
                    >
                      <div className="chatbot-markdown">
                        <ReactMarkdown>{message.text}</ReactMarkdown>
                      </div>
                      {message.time ? (
                        <div
                          className={
                            isUserMessage
                              ? 'mt-2 text-right text-[11px] text-orange-100'
                              : 'mt-2 text-right text-[11px] text-slate-400'
                          }
                        >
                          {message.time}
                        </div>
                      ) : null}
                    </div>
                  </div>
                );
              })}

              {loading ? (
                <div className="flex justify-start gap-2">
                  <div className="mt-1 flex h-8 w-8 shrink-0 items-center justify-center rounded-xl bg-orange-600 text-xs font-black text-white">
                    <RobotIcon className="h-5 w-5" />
                  </div>
                  <div className="rounded-2xl rounded-bl-md border border-slate-200 bg-white px-4 py-3 shadow-sm">
                    <div className="flex items-center gap-1" aria-label="Đang soạn trả lời">
                      <span className="h-2 w-2 animate-bounce rounded-full bg-slate-500" />
                      <span className="h-2 w-2 animate-bounce rounded-full bg-slate-500 [animation-delay:120ms]" />
                      <span className="h-2 w-2 animate-bounce rounded-full bg-slate-500 [animation-delay:240ms]" />
                    </div>
                  </div>
                </div>
              ) : null}

              <div ref={bottomRef} />
            </div>
          </div>

          <form
            className="flex items-center gap-2 border-t border-slate-200 bg-white p-3"
            onSubmit={(event) => {
              event.preventDefault();
              handleSend();
            }}
          >
            <input
              className="h-12 min-w-0 flex-1 rounded-full border border-slate-200 bg-slate-50 px-4 text-sm font-semibold text-slate-800 outline-none transition placeholder:text-slate-400 focus:border-orange-500 focus:bg-white focus:ring-4 focus:ring-orange-100"
              placeholder="Nhập câu hỏi..."
              type="text"
              value={input}
              onChange={(event) => setInput(event.target.value)}
            />

            <button
              className="h-12 rounded-full bg-orange-600 px-5 text-sm font-black text-white transition hover:bg-orange-700 active:scale-[0.98] disabled:cursor-not-allowed disabled:bg-slate-300"
              disabled={loading || !input.trim()}
              type="submit"
            >
              Gửi
            </button>
          </form>
        </section>
      ) : null}
    </>
  );
}

export default ChatBot;
