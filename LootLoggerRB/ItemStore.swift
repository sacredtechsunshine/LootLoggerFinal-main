//
//  ItemStore.swift
//  LootLoggerRB
//
//  Created by P.Breaker on 10/7/25.
//
import UIKit

class ItemStore {

    var allItems = [Item]()
    let itemArchiveURL: URL = {
        let documentsDirectories =
            FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)
        let documentDirectory = documentsDirectories.first!
        return documentDirectory.appendingPathComponent("items.plist")
    }()

    @discardableResult
    func createItem() -> Item {
        let newItem = Item(random: true)
        allItems.append(newItem)
        return newItem
    }

    func removeItem(_ item: Item) {
        if let index = allItems.firstIndex(of: item) {
            allItems.remove(at: index)
        }
    }

    func moveItem(from fromIndex: Int, to toIndex: Int) {
        if fromIndex == toIndex { return }

        let movedItem = allItems[fromIndex]
        allItems.remove(at: fromIndex)
        allItems.insert(movedItem, at: toIndex)
    }

    @objc func saveChanges() throws {
        print("Saving items to: \(itemArchiveURL)")
        let encoder = PropertyListEncoder()
        let data = try encoder.encode(allItems)
        try data.write(to: itemArchiveURL, options: [.atomic])
        print("Saved all of the items")
    }

    // Wrapper for NotificationCenter (handles errors)
    @objc func saveChangesNotification() {
        do {
            try saveChanges()
        } catch {
            print("Error saving items in background: \(error)")
        }
    }

    init() {
        // Load saved items
        do {
            let data = try Data(contentsOf: itemArchiveURL)
            let decoder = PropertyListDecoder()
            allItems = try decoder.decode([Item].self, from: data)
        } catch {
            print("Error reading saved items: \(error)")
        }

        // Observe app background notification
        let notificationCenter = NotificationCenter.default
        notificationCenter.addObserver(self,
                                       selector: #selector(saveChangesNotification),
                                       name: UIScene.didEnterBackgroundNotification,
                                       object: nil)
    }

}

