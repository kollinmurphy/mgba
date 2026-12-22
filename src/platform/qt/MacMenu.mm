/* This Source Code Form is subject to the terms of the Mozilla Public
 * License, v. 2.0. If a copy of the MPL was not distributed with this
 * file, You can obtain one at http://mozilla.org/MPL/2.0/. */
#include "MacMenu.h"

#import <AppKit/AppKit.h>

static void restoreSubmenuActions(NSMenu* menu) {
	for (NSMenuItem* item in menu.itemArray) {
		if (item.hasSubmenu) {
			item.action = @selector(submenuAction:);
			item.target = nil;
			restoreSubmenuActions(item.submenu);
		}
	}
}

void QGBA::fixMacSubmenuActions() {
	// Qt 5 gives submenu items the same action as ordinary items, so clicking
	// one "triggers" it and closes the menu. Qt may reassign the action whenever
	// it syncs an item, so restore AppKit's action each time tracking begins.
	[[NSNotificationCenter defaultCenter] addObserverForName:NSMenuDidBeginTrackingNotification
		object:nil
		queue:nil
		usingBlock:^(NSNotification* note) {
			restoreSubmenuActions(note.object);
		}];
}
