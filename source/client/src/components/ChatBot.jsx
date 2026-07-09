import { useRef, useState, useEffect } from "react";
import { sendMessage } from "../services/shared/chatService";
import ReactMarkdown from "react-markdown";
import messengerIcon from "../assets/icons/messenger.png";
import zaloIcon from "../assets/icons/zalo.png";

function ChatBot() {
  const [open, setOpen] = useState(false);
  const [input, setInput] = useState("");
  const [loading, setLoading] = useState(false);

  const [messages, setMessages] = useState([
    {
      sender: "ai",
      text: "👋 Xin chào! Tôi là trợ lý AI của Chill n Free.\nTôi có thể giúp bạn tìm tour, giá tour và lịch trình."
    }
  ]);

  const bottomRef = useRef(null);

  useEffect(() => {
    bottomRef.current?.scrollIntoView({
      behavior: "smooth"
    });
  }, [messages]);

  async function handleSend() {
    if (!input.trim()) return;

    const question = input;

    setMessages((prev) => [
      ...prev,
      {
        sender: "user",
        text: question,
        time: new Date().toLocaleTimeString("vi-VN", {
          hour: "2-digit",
          minute: "2-digit",
        }),
      }
    ]);

    setInput("");
    setLoading(true);

    try {
      const res = await sendMessage(question);

      if (res.success && res.data?.reply) {
        setMessages((prev) => [
          ...prev,
          {
            sender: "ai",
            text: res.data.reply,
            time: new Date().toLocaleTimeString("vi-VN", {
              hour: "2-digit",
              minute: "2-digit",
            }),
          }
        ]);
      } else {
        setMessages((prev) => [
          ...prev,
          {
            sender: "ai",
            text: res.message || "AI chưa có phản hồi.",
          },
        ]);
      }
    } catch (err) {
      setMessages((prev) => [
        ...prev,
        {
          sender: "ai",
          text: "❌ Không thể kết nối AI."
        }
      ]);
    }

    setLoading(false);
  }

  
  return (
    <>
{/* Floating Contact */}
<div className="fixed bottom-28 right-6 z-50 flex flex-col items-center gap-3">

  {/* Messenger */}
  <a
    href="https://m.me/TEN_PAGE_FACEBOOK"
    target="_blank"
    rel="noreferrer"
    className="group flex h-14 w-14 items-center justify-center rounded-full bg-white shadow-2xl transition-all duration-300 hover:scale-110 hover:-translate-y-1"
  >
    <img
      src={messengerIcon}
      alt="Messenger"
      className="h-8 w-8"
    />
  </a>

  {/* Zalo */}
  <a
    href="https://zalo.me/SODIENTHOAI"
    target="_blank"
    rel="noreferrer"
    className="group flex h-14 w-14 items-center justify-center rounded-full bg-white shadow-2xl transition-all duration-300 hover:scale-110 hover:-translate-y-1"
  >
    <img
      src={zaloIcon}
      alt="Zalo"
      className="h-8 w-8"
    />
  </a>

</div>

      {/* Button */}
      <button
        onClick={() => setOpen(!open)}
        className="fixed bottom-6 right-5 z-50 flex h-16 w-16 items-center justify-center rounded-full bg-gradient-to-r from-orange-500 to-red-500 text-3xl text-white shadow-2xl transition-all duration-300 hover:scale-110 animate-pulse"
      >
        🤖
      </button>

      {/* Chat Window */}
      {open && (
        <div className="fixed bottom-24 right-6 z-50 flex h-[550px] w-[380px] flex-col rounded-2xl bg-white shadow-2xl border">
          {/* Header */}
          <div className="flex items-center justify-between rounded-t-2xl bg-gradient-to-r from-orange-500 to-red-500 p-4 text-white">

            <div className="flex items-center gap-3">

              <div className="flex h-12 w-12 items-center justify-center rounded-full bg-white text-2xl text-orange-500">
                🤖
              </div>

              <div>

                <div className="font-bold text-lg">
                  Chill n Free AI
                </div>

                <div className="flex items-center gap-2 text-xs">

                  <span className="h-2 w-2 rounded-full bg-green-400"></span>

                  Online

                </div>

              </div>

            </div>

            <button
              onClick={() => setOpen(false)}
              className="text-xl hover:scale-110 transition"
            >
              ✕
            </button>

          </div>

          {/* Messages */}
          <div className="flex-1 overflow-y-auto bg-gray-50 p-4">
            <div className="mb-4 flex flex-wrap gap-2">

              {[
                "Tour Sapa",
                "Tour biển",
                "Tour dưới 5 triệu",
                "Khuyến mãi"
              ].map((item) => (

                <button
                  key={item}
                  onClick={() => setInput(item)}
                  className="rounded-full border border-orange-300 bg-white px-3 py-1 text-sm transition hover:bg-orange-500 hover:text-white"
                >
                  {item}
                </button>

              ))}

            </div>
            {messages.map((msg, index) => (

              <div
                key={index}
                className={`mb-4 flex ${msg.sender === "user"
                  ? "justify-end"
                  : "justify-start"
                  }`}
              >

                {msg.sender === "ai" && (
                  <div className="mr-2 flex h-9 w-9 items-center justify-center rounded-full bg-orange-500 text-white">
                    🤖
                  </div>
                )}

                <div
                  className={`max-w-[75%] whitespace-pre-wrap rounded-2xl px-4 py-3 ${msg.sender === "user"
                    ? "bg-orange-500 text-white"
                    : "bg-white shadow"
                    }`}
                >
                  <ReactMarkdown>
                    {msg.text}
                  </ReactMarkdown>
                  {msg.time && (
                    <div className="mt-1 text-right text-[10px] text-white-400">
                      {msg.time}
                    </div>
                  )}
                </div>

              </div>

            ))}

            {loading && (

              <div className="mb-3 flex">

                <div className="rounded-2xl bg-white px-4 py-3 shadow">

                  <div className="flex gap-1 text-xl">

                    <span className="animate-bounce">•</span>

                    <span className="animate-bounce [animation-delay:150ms]">•</span>

                    <span className="animate-bounce [animation-delay:300ms]">•</span>

                  </div>

                </div>

              </div>

            )}

            <div ref={bottomRef}></div>

          </div>

          {/* Input */}
          <div className="flex gap-2 border-t p-3">

            <input
              value={input}
              onChange={(e) => setInput(e.target.value)}
              onKeyDown={(e) => {
                if (e.key === "Enter") {
                  handleSend();
                }
              }}
              placeholder="Nhập câu hỏi..."
              className="flex-1 rounded-full border border-orange-300 px-4 py-2 outline-none focus:border-orange-500"
            />

            <button
              onClick={handleSend}
              className="rounded-full bg-orange-500 px-5 text-xl text-white transition hover:bg-orange-600"
            >
              ➤
            </button>

          </div>

        </div>
      )}
    </>
  );
}

export default ChatBot;