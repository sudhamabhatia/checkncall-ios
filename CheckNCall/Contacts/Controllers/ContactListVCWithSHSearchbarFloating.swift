////
////  ContactListVCWithSHSearchbarFloating.swift
////  CheckNCall
////
////  Created by sudhama on 12/12/18.
////  Copyright © 2018 Muzenly. All rights reserved.
////
//
////
////  ContactListViewController.swift
////  CheckNCall
////
////  Created by sudhama on 07/11/18.
////  Copyright © 2018 Muzenly. All rights reserved.
////
//
//import UIKit
//import Contacts
//import RealmSwift
//import ChameleonFramework
//import SHSearchBar
//
//class ContactListVCWithSHSearchbarFloating: UITableViewController {
//
//  var searchBar: SHSearchBar!
//  var viewConstraints: [NSLayoutConstraint]?
//  var rasterSize: CGFloat = 11.0
//
//  //let searchController = UISearchController(searchResultsController: nil)
//
//  var contacts: Results<Contact>?
//  let itemArray = ["Buy eggs", "boil eggs", "eat eggs", "repeat"]
//
//  override func viewDidLoad() {
//    super.viewDidLoad()
//
//    let searchGlassIconTemplate = UIImage(named: "icon-search")!.withRenderingMode(.alwaysTemplate)
//
//    view.backgroundColor = UIColor.white
//
//    let leftView = imageViewWithIcon(searchGlassIconTemplate, rasterSize: rasterSize)
//    searchBar = defaultSearchBar(withRasterSize: rasterSize, leftView: leftView, rightView: nil, delegate: self)
//    view.addSubview(searchBar)
//
//    setupLayoutConstraints()
//
//    //    DispatchQueue.main.async {
//    //      self.fetchContacts()
//    //    }
//    loadContacts()
//  }
//
//  func setupLayoutConstraints() {
//    let searchbarHeight: CGFloat = 44.0
//    // Deactivate old constraints
//    viewConstraints?.forEach { $0.isActive = false }
//
//    let constraints = [
//      searchBar.topAnchor.constraint(equalTo: view.layoutMarginsGuide.topAnchor, constant: rasterSize),
//      searchBar.leadingAnchor.constraint(equalTo: view.layoutMarginsGuide.leadingAnchor, constant: rasterSize),
//      searchBar.trailingAnchor.constraint(equalTo: view.layoutMarginsGuide.trailingAnchor, constant: -rasterSize),
//      searchBar.heightAnchor.constraint(equalToConstant: searchbarHeight)
//    ]
//
//    NSLayoutConstraint.activate(constraints)
//
//    if viewConstraints != nil {
//      UIView.animate(withDuration: 0.25) {
//        self.view.layoutIfNeeded()
//      }
//    }
//
//    viewConstraints = constraints
//  }
//
//  func imageViewWithIcon(_ icon: UIImage, rasterSize: CGFloat) -> UIImageView {
//    let imgView = UIImageView(image: icon)
//    imgView.frame = CGRect(x: 0, y: 0, width: icon.size.width + rasterSize * 2.0, height: icon.size.height)
//    imgView.contentMode = .center
//    imgView.tintColor = UIColor(red: 0.75, green: 0, blue: 0, alpha: 1)
//    return imgView
//  }
//
//  func defaultSearchBar(withRasterSize rasterSize: CGFloat, leftView: UIView?, rightView: UIView?, delegate: SHSearchBarDelegate, useCancelButton: Bool = true) -> SHSearchBar {
//    var config = defaultSearchBarConfig(rasterSize)
//    config.leftView = leftView
//    config.rightView = rightView
//    config.useCancelButton = useCancelButton
//
//    if leftView != nil {
//      config.leftViewMode = .always
//    }
//
//    if rightView != nil {
//      config.rightViewMode = .unlessEditing
//    }
//
//    let bar = SHSearchBar(config: config)
//    bar.delegate = delegate
//    bar.placeholder = NSLocalizedString("sbe.textfieldPlaceholder.default", comment: "")
//    bar.updateBackgroundImage(withRadius: 6, corners: [.allCorners], color: UIColor.white)
//    bar.layer.shadowColor = UIColor.black.cgColor
//    bar.layer.shadowOffset = CGSize(width: 0, height: 3)
//    bar.layer.shadowRadius = 5
//    bar.layer.shadowOpacity = 0.25
//    return bar
//  }
//
//  func defaultSearchBarConfig(_ rasterSize: CGFloat) -> SHSearchBarConfig {
//    var config: SHSearchBarConfig = SHSearchBarConfig()
//    config.rasterSize = rasterSize
//    //    config.cancelButtonTitle = NSLocalizedString("sbe.general.cancel", comment: "")
//    config.cancelButtonTextAttributes = [.foregroundColor : UIColor.darkGray]
//    config.textContentType = UITextContentType.fullStreetAddress.rawValue
//    config.textAttributes = [.foregroundColor : UIColor.gray]
//    return config
//  }
//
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
//////MARK: - Search Bar methods
//extension ContactListViewController: SHSearchBarDelegate {
//  func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
//    showFilteredContacts(query: searchBar.text!)
//  }
//
//  func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
//    if searchBar.text?.count == 0 {
//      loadContacts()
//      //      DispatchQueue.main.async {
//      //        searchBar.resignFirstResponder()
//      //      }
//    } else {
//      showFilteredContacts(query: searchBar.text!)
//    }
//  }
//
//  func searchBarCancelButtonClicked(_ searchBar: UISearchBar) {
//    searchBar.text! = ""
//    DispatchQueue.main.async {
//      searchBar.resignFirstResponder()
//    }
//    loadContacts()
//  }
//}
//
