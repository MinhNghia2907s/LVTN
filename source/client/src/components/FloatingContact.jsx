import messengerIcon from '../assets/icons/messenger.png';
import zaloIcon from '../assets/icons/zalo.png';

const CONTACT_CHANNELS = [
  {
    key: 'messenger',
    label: 'Messenger',
    icon: messengerIcon,
    url: import.meta.env.VITE_MESSENGER_URL,
  },
  {
    key: 'zalo',
    label: 'Zalo',
    icon: zaloIcon,
    url: import.meta.env.VITE_ZALO_URL,
  },
];

function normalizeContactUrl(rawUrl) {
  const value = String(rawUrl || '').trim();

  if (!value) {
    return { status: 'empty', url: '' };
  }

  try {
    const parsedUrl = new URL(value);
    const isAllowedProtocol = parsedUrl.protocol === 'https:' || parsedUrl.protocol === 'http:';

    if (!isAllowedProtocol) {
      return { status: 'invalid', url: '' };
    }

    return { status: 'valid', url: parsedUrl.href };
  } catch {
    return { status: 'invalid', url: '' };
  }
}

function FloatingContact({ hidden = false }) {
  const contactLinks = CONTACT_CHANNELS.map((channel) => ({
    ...channel,
    ...normalizeContactUrl(channel.url),
  }));

  if (hidden || contactLinks.length === 0) {
    return null;
  }

  return (
    <div className="fixed bottom-24 right-4 z-40 flex flex-col items-center gap-2.5 sm:bottom-28 sm:right-5 sm:gap-3">
      {contactLinks.map((channel) => {
        const baseClassName =
          'flex h-11 w-11 items-center justify-center rounded-full border border-slate-200 bg-white shadow-lg shadow-slate-950/10 transition duration-200 sm:h-12 sm:w-12';

        if (channel.status !== 'valid') {
          return (
            <button
              aria-label={`${channel.label} chưa được cấu hình đúng`}
              className={`${baseClassName} cursor-not-allowed opacity-55`}
              disabled
              key={channel.key}
              title={`${channel.label} chưa được cấu hình đúng`}
              type="button"
            >
              <img alt={channel.label} className="h-6 w-6 sm:h-7 sm:w-7" src={channel.icon} />
            </button>
          );
        }

        return (
          <a
            aria-label={`Mở ${channel.label}`}
            className={`${baseClassName} hover:-translate-y-1 hover:border-orange-200 hover:shadow-xl active:scale-[0.97]`}
            href={channel.url}
            key={channel.key}
            rel="noreferrer"
            target="_blank"
            title={`Mở ${channel.label}`}
          >
            <img alt={channel.label} className="h-6 w-6 sm:h-7 sm:w-7" src={channel.icon} />
          </a>
        );
      })}
    </div>
  );
}

export default FloatingContact;
