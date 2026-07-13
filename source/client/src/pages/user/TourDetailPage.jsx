import { useEffect, useMemo, useState } from 'react';
import { Link, useParams } from 'react-router-dom';
import SectionHeading from '../../components/SectionHeading.jsx';
import { getTourDetail } from '../../services/user/tourService.js';
import { formatCurrency, formatDate } from '../../utils/formatters.js';
import { handleTourImageError } from '../../utils/tourImageFallback.js';

function TourDetailPage() {
  const { tourId } = useParams();

  const [tour, setTour] = useState(null);
  const [countdown, setCountdown] = useState({
    day: 0,
    hour: 0,
    minute: 0,
    second: 0,
  });
  const [errorMessage, setErrorMessage] = useState('');

  useEffect(() => {
    async function loadTour() {
      try {
        const data = await getTourDetail(tourId);
        setTour(data);
        setErrorMessage('');
      } catch (error) {
        setTour(null);
        setErrorMessage(error.message);
      }
    }

    loadTour();
  }, [tourId]);
  useEffect(() => {
    if (!tour?.promotion) return;

    // Demo: khuyến mãi còn 3 ngày
    const end = new Date();
    end.setDate(end.getDate() + 3);

    const timer = setInterval(() => {
      const now = new Date();

      const diff = end - now;

      if (diff <= 0) {
        clearInterval(timer);
        setCountdown('Đã kết thúc');
        return;
      }

      const day = Math.floor(diff / (1000 * 60 * 60 * 24));
      const hour = Math.floor(
        (diff % (1000 * 60 * 60 * 24)) /
        (1000 * 60 * 60)
      );
      const minute = Math.floor(
        (diff % (1000 * 60 * 60)) /
        (1000 * 60)
      );

      setCountdown({
        day,
        hour,
        minute,
        second: Math.floor((diff % (1000 * 60)) / 1000),
      });
    }, 1000);

    return () => clearInterval(timer);
  }, [tour]);

  const finalPrice = useMemo(() => {
    if (!tour) return 0;

    if (!tour.promotion) return tour.price;

    if (tour.promotion.discountType === 'percent') {
      return (
        tour.price -
        (tour.price * Number(tour.promotion.discountValue)) / 100
      );
    }

    return tour.price - Number(tour.promotion.discountValue);
  }, [tour]);

  if (!tour) {
    return (
      <div className="container empty-panel">
        <h2>{errorMessage || 'Không tìm thấy tour'}</h2>

        <Link className="button button-primary" to="/tours">
          Quay lại danh sách tour
        </Link>
      </div>
    );
  }

  return (
    <div className="container page-stack">
      <section className="detail-hero">
        <img
          src={tour.image}
          alt={tour.title}
          className="detail-cover"
          onError={handleTourImageError}
        />
        {tour.promotion && (
          <div className="hero-discount">
            -{tour.promotion.discountValue}
            {tour.promotion.discountType === 'percent' ? '%' : 'đ'}
          </div>
        )}

        <div className="detail-summary">
          <p className="section-eyebrow">{tour.category}</p>

          <h1>{tour.title}</h1>
          {tour.promotion && (
            <div className="detail-promotion">
              <span className="detail-promotion-badge">
                🔥 Đang giảm {tour.promotion.discountValue}
                {tour.promotion.discountType === 'percent' ? '%' : 'đ'}
              </span>
            </div>
          )}
          <p>{tour.description}</p>

          <div className="chip-row">
            <span className="chip">
              🔥 {Math.floor(tour.reviewCount * 2.8)} lượt đặt
            </span>
            <span className="chip">{tour.location}</span>
            <span className="chip">{tour.duration}</span>
            <span className="chip">
              Khởi hành từ {tour.departurePoint}
            </span>
            <span className="chip">
              ⭐ {tour.rating}/5 ({tour.reviewCount} đánh giá)
            </span>
          </div>

          <div className="detail-actions">
            <Link
              className="button button-primary"
              to={`/booking/${encodeURIComponent(tourId)}`}
            >
              Đặt tour ngay
            </Link>

            <Link
              className="button button-secondary"
              to="/tours"
            >
              Xem tour khác
            </Link>
          </div>
        </div>
      </section>

      <section className="detail-grid">
        <div className="detail-left">
          <div className="content-card">
            <SectionHeading
              eyebrow="Điểm nhấn tour"
              title="Những trải nghiệm nổi bật"
              description="Từ cảnh sắc, điểm check-in đến nhịp nghỉ dưỡng, đây là những điều khiến hành trình này luôn được nhiều du khách ưu tiên lựa chọn."
            />

            <div className="chip-row">
              {tour.highlights.map((item) => (
                <span
                  key={item}
                  className="chip chip-solid"
                >
                  {item}
                </span>
              ))}
            </div>
          </div>

          <div className="content-card">
            <SectionHeading
              eyebrow="Thông tin nhanh"
              title="Những điều cần biết"
              description="Các thông tin quan trọng giúp bạn chuẩn bị tốt hơn trước chuyến đi."
            />

            <div className="tour-quick-info">

              <div className="quick-info-item">
                <span className="quick-info-icon">🚌</span>
                <div>
                  <strong>Phương tiện</strong>
                  <p>Xe du lịch đời mới</p>
                </div>
              </div>

              <div className="quick-info-item">
                <span className="quick-info-icon">🏨</span>
                <div>
                  <strong>Lưu trú</strong>
                  <p>Khách sạn tiêu chuẩn</p>
                </div>
              </div>

              <div className="quick-info-item">
                <span className="quick-info-icon">🍽</span>
                <div>
                  <strong>Bữa ăn</strong>
                  <p>Theo chương trình</p>
                </div>
              </div>

              <div className="quick-info-item">
                <span className="quick-info-icon">🩺</span>
                <div>
                  <strong>Bảo hiểm</strong>
                  <p>Có bảo hiểm du lịch</p>
                </div>
              </div>

              <div className="quick-info-item">
                <span className="quick-info-icon">👨‍💼</span>
                <div>
                  <strong>Hướng dẫn viên</strong>
                  <p>Chuyên nghiệp</p>
                </div>
              </div>

              <div className="quick-info-item">
                <span className="quick-info-icon">📞</span>
                <div>
                  <strong>Hỗ trợ</strong>
                  <p>24/7</p>
                </div>
              </div>

            </div>
          </div>
        </div>

        <aside className="sidebar-card">
          <small>Giá từ</small>

          {tour.promotion ? (
            <>
              <div className="price-old">
                {formatCurrency(tour.price)}
              </div>

              <div className="price-current">
                {formatCurrency(finalPrice)}
              </div>

              <div className="price-saving">
                Tiết kiệm {formatCurrency(tour.price - finalPrice)}
              </div>
            </>
          ) : (
            <div className="price-current">
              {formatCurrency(tour.price)}
            </div>
          )}

          {tour.promotion && (
            <div className="promotion-box">

              <div className="promotion-countdown">

                <div className="countdown-title">
                  ⏰ Khuyến mãi kết thúc sau
                </div>

                <div className="countdown-wrapper">

                  <div className="countdown-item">
                    <span>{String(countdown.day).padStart(2, '0')}</span>
                    <small>Ngày</small>
                  </div>

                  <div className="countdown-separator">:</div>

                  <div className="countdown-item">
                    <span>{String(countdown.hour).padStart(2, '0')}</span>
                    <small>Giờ</small>
                  </div>

                  <div className="countdown-separator">:</div>

                  <div className="countdown-item">
                    <span>{String(countdown.minute).padStart(2, '0')}</span>
                    <small>Phút</small>
                  </div>

                  <div className="countdown-separator">:</div>

                  <div className="countdown-item">
                    <span>{String(countdown.second).padStart(2, '0')}</span>
                    <small>Giây</small>
                  </div>

                </div>

              </div>

              <div className="promotion-divider">

              </div>

              <div className="promotion-info">

                <div>

                  <strong>🎁 Mã giảm giá</strong>

                  <p>{tour.promotion.name}</p>

                  <small>
                    Giảm {tour.promotion.discountValue}
                    {tour.promotion.discountType === 'percent' ? '%' : 'đ'}
                    {' • '}
                    Áp dụng từ {tour.promotion.minTravelers} khách
                  </small>

                </div>

                <span className="promotion-code">
                  {tour.promotion.code}
                </span>

              </div>

            </div>
          )}

          <p>
            Chi phí đã bao gồm nhiều tiện ích thiết yếu để bạn an tâm
            lên kế hoạch và chốt lịch khởi hành phù hợp.
          </p>

          <ul className="detail-list">
            {tour.inclusions.map((item) => (
              <li key={item}>{item}</li>
            ))}
          </ul>
        </aside>
      </section>

      <section className="content-card">
        <SectionHeading
          eyebrow="Lịch trình tour"
          title="Theo dõi hành trình từng ngày"
          description="Lịch trình được sắp xếp rõ ràng để bạn dễ hình dung nhịp di chuyển."
        />

        <div className="itinerary-list">
          {tour.itinerary.map((item) => (
            <article
              key={item.day}
              className="itinerary-card"
            >
              <strong>{item.day}</strong>

              <h3>{item.title}</h3>

              <p>{item.description}</p>
            </article>
          ))}
        </div>
      </section>

      <section className="content-card">
        <SectionHeading
          eyebrow="Lịch khởi hành"
          title="Lựa chọn ngày đi phù hợp"
          description="Chọn ngày khởi hành phù hợp với lịch của bạn."
        />

        <div className="departure-grid">
          {tour.departures.map((item) => (
            <article
              key={item.id}
              className="departure-card"
            >
              <span className="status-pill payment-waiting">
                {item.label}
              </span>

              <h3>{formatDate(item.date)}</h3>

              <p>Còn {item.slots} chỗ</p>
              <div className="slot-progress">
                <div
                  className="slot-progress-bar"
                  style={{
                    width: `${(item.slots / 20) * 100}%`
                  }}
                />
              </div>
              {item.slots <= 5 && (
                <div className="slot-warning">
                  ⚠ Chỉ còn vài chỗ!
                </div>
              )}
              {tour.promotion ? (
                <>
                  <div className="departure-old-price">
                    {formatCurrency(item.price)}
                  </div>

                  <strong className="departure-new-price">
                    {formatCurrency(
                      tour.promotion.discountType === 'percent'
                        ? item.price -
                        item.price *
                        Number(tour.promotion.discountValue) /
                        100
                        : item.price -
                        Number(tour.promotion.discountValue)
                    )}
                  </strong>
                </>
              ) : (
                <strong>{formatCurrency(item.price)}</strong>
              )}

              <Link
                className="button button-secondary"
                to={`/booking/${encodeURIComponent(tourId)}`}
              >
                Chọn lịch này
              </Link>
            </article>
          ))}
        </div>
      </section>
    </div>
  );
}

export default TourDetailPage;
