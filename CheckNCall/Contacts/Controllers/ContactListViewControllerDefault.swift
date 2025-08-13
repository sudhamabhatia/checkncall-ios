//
//  ContactListViewControllerDefault.swift
//  CheckNCall
//
//  Created by sudhama on 11/12/18.
//  Copyright © 2018 Muzenly. All rights reserved.
//

//
//  ContactListViewControllerDefault.swift
//  CheckNCall
//
//  Created by sudhama on 07/11/18.
//  Copyright © 2018 Muzenly. All rights reserved.
//

//import UIKit
//import Contacts
//import RealmSwift
//import ChameleonFramework
//
//class ContactListViewControllerDefault: UITableViewController {
//
//  @IBOutlet weak var searchBar: UISearchBar!
//
//  let searchController = UISearchController(searchResultsController: nil)
//
//  var contacts: Results<Contact>?
//  let itemArray = ["Buy eggs", "boil eggs", "eat eggs", "repeat"]
//
//  override func viewDidLoad() {
//    super.viewDidLoad()
//
//    /*
//     ** Please refer the following documentation
//     https://developer.apple.com/documentation/uikit/view_controllers/displaying_searchable_content_by_using_a_search_controller
//     */
//
//    // Setup the Search Controller
//    searchController.searchResultsUpdater = self
//    searchController.obscuresBackgroundDuringPresentation = false
//    searchController.searchBar.placeholder = "Search by name, number"
//    searchController.searchBar.autocapitalizationType = .none
//
//
//    if #available(iOS 11.0, *) {
//      // For iOS 11 and later, place the search bar in the navigation bar.
//      navigationItem.searchController = searchController
//
//      // Make the search bar always visible.
//      navigationItem.hidesSearchBarWhenScrolling = false
//    } else {
//      // For iOS 10 and earlier, place the search controller's search bar in the table view's header.
//      tableView.tableHeaderView = searchController.searchBar
//    }
//
//    // to make sure that the input text field has a background color of white
//    for textField in searchController.searchBar.subviews.first!.subviews where textField is UITextField {
//      textField.subviews.first?.backgroundColor = .white
//      textField.subviews.first?.layer.cornerRadius = 10.5 //I set 10.5 because is approximately the system value
//      textField.subviews.first?.layer.masksToBounds = true
//      //... Continue changing more properties
//    }
//
//    // Change the Color of the Cancel button on the UI Searchbar
//    UIBarButtonItem.appearance(whenContainedInInstancesOf: [UISearchBar.self]).setTitleTextAttributes([NSAttributedStringKey(rawValue: NSAttributedStringKey.foregroundColor.rawValue): UIColor.blue], for: .normal)
//
//    //searchController.searchResultsController?.view.isHidden = false
//    navigationItem.searchController = searchController
//    definesPresentationContext = true
//
//    //    DispatchQueue.main.async {
//    //      self.fetchContacts()
//    //    }
//    loadContacts()
//  }
//
//  func searchBarIsEmpty() -> Bool {
//    // Returns true if the text is empty or nil
//    return searchController.searchBar.text?.isEmpty ?? true
//  }
//
//  func filterContentForSearchText(_ searchText: String, scope: String = "All") {
//    showFilteredContacts(query: searchText)
//    //tableView.reloadData()
//  }
//
//  private func sanitizePhoneNumber(currentNumber: String) -> String {
//    var phoneNumber: String = currentNumber.replacingOccurrences(of: " ", with: "")
//    //phoneNumber = phoneNumber.replacingOccurrences(of: "0", with: "+91")
//    phoneNumber = phoneNumber.replacingOccurrences(of: "(", with: "")
//    phoneNumber = phoneNumber.replacingOccurrences(of: ")", with: "")
//    phoneNumber = phoneNumber.replacingOccurrences(of: "-", with: "")
//    return phoneNumber
//  }
//
//  //private func fetchContacts() -> Array<Contact> {
//  private func fetchContacts(){
//    print("Attempting to fetch contacts today..")
//    var results: [CNContact] = []
//    let store = CNContactStore()
//
//    store.requestAccess(for: .contacts) { (granted, err) in
//      if let err = err {
//        print("Failed to request access:", err)
//        return
//      }
//
//      if granted {
//        print("Access granted")
//        let contactStore = CNContactStore()
//        let keysToFetch = [
//          //CNContactFormatter.descriptorForRequiredKeys(for: .fullName),
//          CNContactIdentifierKey,
//          CNContactTypeKey,
//          CNContactInstantMessageAddressesKey,
//          CNContactGivenNameKey,
//          CNContactFamilyNameKey,
//          CNContactNamePrefixKey,
//          CNContactMiddleNameKey,
//          CNContactEmailAddressesKey,
//          CNContactPhoneNumbersKey,
//          CNContactImageDataAvailableKey,
//          CNContactThumbnailImageDataKey]
//
//        // Get all the containers
//        var allContainers: [CNContainer] = []
//        do {
//          allContainers = try contactStore.containers(matching: nil)
//        } catch {
//          print("Error fetching containers")
//        }
//
//        // Iterate all containers and append their contacts to our results array
//        // the container with name "Card" seems to be appended to by truecaller
//        // in order to identify the list of spammers in your area possibly
//        // there are millions of scammers. Seems like truecaller has to
//        // block a list of spammers before hand as opposed to on the fly.
//
//        for container in allContainers {
//          //if container.name != "Card" {
//          let fetchPredicate = CNContact.predicateForContactsInContainer(withIdentifier: container.identifier)
//
//          do {
//            let contactObjectFromContainer = try contactStore.unifiedContacts(matching: fetchPredicate, keysToFetch: keysToFetch as [CNKeyDescriptor])
//            results.append(contentsOf: contactObjectFromContainer)
//          } catch {
//            print("Error fetching results for container")
//          }
//          //}
//        }
//
//
//        for contact in results {
//          //print(contact.phoneNumbers)
//          print(contact.namePrefix)
//          print(contact.givenName)
//          print(contact.middleName)
//          print(contact.familyName)
//          print(contact.identifier)
//          print(contact.contactType)
//          let contactItem = Contact()
//          contactItem.namePrefix = contact.namePrefix
//          contactItem.firstName = contact.givenName
//          contactItem.middleName = contact.middleName
//          contactItem.lastName = contact.familyName
//          contactItem.contactId = contact.identifier
//
//          let phoneNumber = contact.phoneNumbers.first?.value.stringValue ?? ""
//          let sanitizedPhoneNumber = self.sanitizePhoneNumber(currentNumber: phoneNumber)
//          contactItem.displayNumber = sanitizedPhoneNumber
//
//          if contactItem.firstName != "" || contactItem.lastName != "" {
//            contactItem.sortName = contactItem.namePrefix + " " + contactItem.firstName + " " + contactItem.middleName + " " + contactItem.lastName
//          } else {
//            contactItem.sortName = "ZZZZZZZZZZZZ"
//          }
//          //          let email = contact.emailAddresses.first ?? ""
//          //          contactItem.email = email
//
//          self.saveContact(contact: contactItem)
//
//          print(sanitizedPhoneNumber)
//        }
//      } // End of if granted
//    }
//  }
//
//  private func saveContact(contact: Contact) {
//    do {
//      let realm = try Realm()
//      try realm.write {
//        realm.add(contact, update: true)
//      }
//    } catch {
//      print("Error in saving to realm, \(error)")
//    }
//  }
//
//  func loadContacts() {
//    do {
//      let realm = try Realm()
//      contacts = realm.objects(Contact.self).sorted(byKeyPath: "sortName", ascending: true)
//    } catch {
//      print("Error in loading realm, \(error)")
//    }
//    tableView.reloadData()
//  }
//
//  func showFilteredContacts(query: String) {
//    do {
//      let realm = try Realm()
//      contacts = realm
//        .objects(Contact.self)
//        .filter("(firstName CONTAINS[cd] %@) OR (lastName CONTAINS[cd] %@)", query, query)
//        .sorted(byKeyPath: "firstName", ascending: true)
//    } catch {
//      print("Error in loading realm, \(error)")
//    }
//    tableView.reloadData()
//  }
//
//
//  override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
//    return contacts?.count ?? 1
//    //return itemArray.count
//  }
//
//  override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
//
//    //let cell = super.tableView(tableView, cellForRowAt: indexPath)
//    let cell = self.tableView.dequeueReusableCell(withIdentifier: "ContactCell", for: indexPath)
//    if let contact = contacts?[indexPath.row] {
//      var firstName = contact.firstName
//      firstName = contact.firstName.replacingOccurrences(of: " ", with: "")
//
//      var lastName = contact.lastName
//      lastName = contact.lastName.replacingOccurrences(of: " ", with: "")
//
//      if firstName != "" || lastName != "" {
//        cell.textLabel?.text = contact.namePrefix + " " + contact.firstName + " " + contact.middleName + " " + contact.lastName
//      } else if contact.displayNumber != "" {
//        cell.textLabel?.text = contact.displayNumber
//      } else {
//        cell.textLabel?.text = "No Name"
//      }
//      //      else if contact.email != "" {
//      //        cell.textLabel?.text = contact.email
//      //      }
//      //if contact.firstName == "" or
//
//    }
//    //cell.textLabel?.text = itemArray[indexPath.row]
//    return cell
//  }
//
//  override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
//    // so that the grey color after selecting goes away
//    self.tableView.deselectRow(at: indexPath, animated: true)
//  }
//
//}
//
//
//extension ContactListViewController: UISearchResultsUpdating {
//  // MARK: - UISearchResultsUpdating Delegate
//  func updateSearchResults(for searchController: UISearchController) {
//    if searchController.searchBar.text!.count == 0 {
//      loadContacts()
//    } else {
//      filterContentForSearchText(searchController.searchBar.text!)
//    }
//  }
//
//
//}
//
//////MARK: - Search Bar methods
////extension ContactListViewController: UISearchBarDelegate {
////  func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
////    showFilteredContacts(query: searchBar.text!)
////  }
////
////  func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
////    if searchBar.text?.count == 0 {
////      loadContacts()
//////      DispatchQueue.main.async {
//////        searchBar.resignFirstResponder()
//////      }
////    } else {
////      showFilteredContacts(query: searchBar.text!)
////    }
////  }
////
////  func searchBarCancelButtonClicked(_ searchBar: UISearchBar) {
////    searchBar.text! = ""
////    DispatchQueue.main.async {
////      searchBar.resignFirstResponder()
////    }
////    loadContacts()
////  }
////}
