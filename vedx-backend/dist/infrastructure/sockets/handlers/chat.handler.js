export default (_io, socket) => {
    const sendMessage = (_payload) => {
        // ...
    };
    socket.on('chat:message', sendMessage);
};
