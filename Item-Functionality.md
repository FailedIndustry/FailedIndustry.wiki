# Step 1
A player will press an interaction button, then _unhandled_input will be called and it will match the interaction button. This will then call the interaction method on the player
# Step 2
The interaction method on the player will draw a ray cast out from the camera to see what object it interacts with. It will then filter through the schema of the object's methods to find if it has an interactive method on it. If it does, it will call that method on the item
# Step 3
The item's interaction method will call an RPC on the server, which will then verify that the client is allowed and able to perform this action. Then it will call the RPC update_state on the item across all players
# Step 4
Update_state can be whatever the interaction is actually supposed to be and this will be called on all clients.