import cors from 'cors';
import config from '../../config/index.js';
const corsOptions = {
    origin: config.corsOrigin,
    methods: 'GET,HEAD,PUT,PATCH,POST,DELETE',
    preflightContinue: false,
    optionsSuccessStatus: 204,
};
export default cors(corsOptions);
