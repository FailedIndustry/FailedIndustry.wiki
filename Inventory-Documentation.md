# Inventory
The inventory system was once thought to be a relatively simplistic beast to tackle, but it has defied all expectations.

## Goals
### Authoritative state
We seek to keep important state, like player inventory, minimal and self-modifying. This means that we do not want the *inventory GUI* to be directly modifying the *inventory* or making decisions on what is valid or not. Nor do we even want the *inventory GUI* to be calling to the *inventory* to make these decisions for it. Rather, we see the *inventory GUI* to be an interface by which the *player* can perform actions.

### Deterministic code
We also seek to have very deterministic code that is not changed at runtime, or if it is, it is predictable. This is what prompted our first refactor of the inventory system.

### Abstraction layers and single-responsibility modules
To provide a clear path for modification, better extensibility, and cleaner code generally, we seek to create separate modules when one gets too big or has too many responsibilities

## Resolutions
### Authoritative state
#### Inventory
We provide an inventory module in the form of a gdscript class. This is generally meant to be injected in the form of a variable to an object that needs an inventory. The inventory module is only meant to be used to directly modify the inventory, like removing or adding items. In keeping the scope of the inventory module lean, it only needs an array of *ItemWrappers* to initialize, which will keep network overhead low when it is implemented.

#### Inventory GUI
The inventory GUI provides a visual to the player of what their inventory is. This is the entire scope of the inventory GUI. Any swapping, dropping, equipping, etc is not done by the inventory GUI, but rather by the Inventory GUI Control. 

However, there will be user inputs to the inventory GUI that will have to be passed back to the inventory GUI Control. This is done by getting the owner, getting the owner's inventory GUI Control, and then calling the proper handling method on that. Here is where it happens.

**Slot.gd**
```gdscript
func _on_gui_input(event):
	...	
	if event is InputEventMouseButton and event.is_pressed():
		item_owner.inventory_control._slot_clicked(self, event.button_index)
```
**InventoryGUICtrl**
```gdscript
func _slot_clicked(slot: Slot, button_index: int):
	if button_index == MOUSE_BUTTON_LEFT:
		press_on_item(slot)
	elif button_index == MOUSE_BUTTON_RIGHT:
		show_item_menu(slot)
```
### And

**InventoryGUI**
```gdscript
func _on_gui_input(event):
	if event is InputEventMouseButton and event.is_pressed():
			inv_owner.inventory_control._inventory_gui_clicked(self, event.button_index)
```
**InventoryGUICtrl**
```
func _inventory_gui_clicked(gui: Inventory_GUI, button_index: int):
	grabbed_visual.hide()
	grabbed_slot = null
	clear_item_menu()
```
These are the only two places where input is passed. This is an entirely deterministic method of handling input without signals or any cleanup required.


#### Inventory GUI Control
The inventory GUI Control, as seen prior handles user input. It has a control node that takes in user input to the background (anywhere that is not the inventory GUI itself) to handle dropping, but it has to get user input to slots and the GUI itself from their respective objects.

This is also the general abstraction layer to the GUI.

#### Inventory GUI problems & resolutions
The inventory GUI is comprised of different categories. The categories are panel containers that have a label for the category and a grid for item slots. Item slots are panel containers that have a set background and display the item type's texture and quantity. The GUI, category, and slot are different scenes. This presents an issue of communication between them. The most general form of resolution to this is to provide an owner to every scene. If the scene needs to do something, the owner will be able to do all of the functions it needs. However, other solutions are case-dependent, like this:

**InventoryGUI**
```gdscript
	for category in category_container.get_children():
		if category is PanelContainer: continue
		
		if category.label == item.item_type.category:
```
Here, we loop through all children in the category container, skipping the PanelContainer, which is the header for the inventory. Then we have to access the labels (which as of now are the authoritative state of which category it is) to see if the category matches.
