export const asyncHandlerUtil = (fn) => {
    return (req, res, next) => {
        Promise.resolve(fn(req, res, next)).catch(next);
    };
};
export default asyncHandlerUtil;
