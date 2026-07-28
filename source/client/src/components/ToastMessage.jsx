import { useEffect } from 'react';

function ToastMessage({ message, onClose, tone = 'success' }) {
  useEffect(() => {
    if (!message || !onClose) {
      return undefined;
    }

    const timer = window.setTimeout(onClose, 3600);

    return () => window.clearTimeout(timer);
  }, [message]);

  if (!message) {
    return null;
  }

  return (
    <div className={`app-toast app-toast-${tone}`} role="status" aria-live="polite">
      <span className="app-toast-mark" aria-hidden="true" />
      <p>{message}</p>
      {onClose ? (
        <button className="app-toast-close" type="button" aria-label="Đóng thông báo" onClick={onClose}>
          &times;
        </button>
      ) : null}
    </div>
  );
}

export default ToastMessage;
