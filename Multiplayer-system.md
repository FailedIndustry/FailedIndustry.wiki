# Client-server interaction
## Game state change requests
*A request to the game to change state of something that it outside of the players traditional authority (for instance, open a door or press a button that moves an object)*

Upon any client request for update in game state, the client must send a reliable request (tcp-like) to the server for the server to run the state change (including any raycasting or the like) on it’s end and then propagate it across clients.

## Client state change request
*A notification/request to the server of a change in state under clients traditional authority (player movement)*

### Option 1: movement based
Every time a player moves, a notification will be sent to the server of the movement along with a timestamp of when the movement occurred. We have scale of how much to trust the player in the event of a late packet. In the case of no trust, we don’t do any server side calculation of movement distance.

If we are trusting the client, we can speed up the movement of the player depending on how much the packet was delayed by, probably targeting <1 second catch up time. There is a certain amount of delay to where we just need to rubber band the client back to prevent odd looking movement. 

### Option 2: position based
More network intensive as more packets will have to be sent from the server to client. Interpolation can be implemented here too, but will probably be harder to implement than movement based. Additional validation of position has to be implemented too and I’m not sure how that would work either.

# Multi-system implementation (advanced)
Although server is used in this page, each of these can just be parallel systems on one machine, and each may have many threads.

## Game Server
The game server will run the game locally (it would be nice to have gpu on here for physics). Every time a packet is received from the authentication server, all updates and requests within the packet will be processed.

## Authentication Server
### Scope
1. Finding and verifying what user is peer is
2. Generating and distributing tokens
3. Decoding requests and messages
4. Serving as an intermediary point

### Inbound Consolidation
The server will receive all client messages, decode them, verify them, and then construct a packet to send to the game server. This should be done in a highly optimized way to reduce latency. Creating a stack buffer and sending the packet when it is full or time limit is reached should be the best way to do this.

This will reduce interrupts and context switches on the game server. Processing a series of updates and requests at one time is much more efficient than many small ones. Additionally, state should only be updated on a regular interval

### Outbound Distribution
The game server will either send a packet out through this server directly to a client, which will just pass through the server, or an update to game state.

This server will replicate player position, and based on this information will decide what players should receive the message. Then it will replicate the message to send to those players.