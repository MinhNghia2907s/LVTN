import { Router } from 'express';
import { getTour, listFeaturedTours, listLandingReviews, listTours } from '../controllers/tourController.js';

const tourRouter = Router();

tourRouter.get('/', listTours);
tourRouter.get('/featured', listFeaturedTours);
tourRouter.get('/reviews/featured', listLandingReviews);
tourRouter.get('/:tourId', getTour);

export default tourRouter;
