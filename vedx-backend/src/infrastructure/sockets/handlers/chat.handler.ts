import { Server, Socket } from 'socket.io';

export default (_io: Server, socket: Socket): void => {
  const sendMessage = (_payload: unknown): void => {
    // ...
  };

  socket.on('chat:message', sendMessage);
};
