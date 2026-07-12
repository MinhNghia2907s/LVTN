import { Link } from 'react-router-dom';
import { formatCurrency } from '../utils/formatters.js';
import { handleTourImageError } from '../utils/tourImageFallback.js';
import { getTourRegionLabel } from '../utils/tourRegions.js';

function TourCard({ tour }) {
  let finalPrice = tour.price;

  if (tour.promotion) {
    if (tour.promotion.discountType === 'percent') {
      finalPrice =
        tour.price -
        (tour.price * Number(tour.promotion.discountValue)) / 100;
    } else {
      finalPrice =
        tour.price - Number(tour.promotion.discountValue);
    }
  }

  return (
    <article className="tour-card">

      {tour.promotion && (
        <div className="discount-ribbon">
          {tour.promotion.discountType === 'percent'
            ? `-${tour.promotion.discountValue}%`
            : `-${formatCurrency(tour.promotion.discountValue)}`}
        </div>
      )}

      <img
        alt={tour.title}
        className="tour-card-image"
        src={tour.image}
        onError={handleTourImageError}
      />

      <div className="tour-card-body">

        <div className="tour-card-topline">
          <span>{tour.category}</span>
          <span>{tour.duration}</span>
        </div>

        <h3>{tour.title}</h3>

        {tour.promotion && (
          <div className="tour-promotion">
            <span className="promotion-badge">
              {tour.promotion.code}
            </span>

            <small>
              Giảm{' '}
              {tour.promotion.discountValue}
              {tour.promotion.discountType === 'percent'
                ? '%'
                : 'đ'}
            </small>
          </div>
        )}

        <p>{tour.description}</p>

        <div className="tour-card-meta">
          <span>{getTourRegionLabel(tour.region)}</span>

          <span>{tour.location}</span>

          <span>
            {tour.rating}/5 ({tour.reviewCount})
          </span>
        </div>

        <div className="tour-card-footer">

          <div className="tour-card-price">

            <small>Giá từ</small>

            {tour.promotion ? (
              <>
                <div className="old-price">
                  {formatCurrency(tour.price)}
                </div>

                <strong className="new-price">
                  {formatCurrency(finalPrice)}
                </strong>
              </>
            ) : (
              <strong className="new-price">
                {formatCurrency(tour.price)}
              </strong>
            )}
          </div>

          <Link
            className="button button-secondary"
            to={`/tours/${tour.id}`}
          >
            Xem chi tiết
          </Link>

        </div>

      </div>
    </article>
  );
}

export default TourCard;
