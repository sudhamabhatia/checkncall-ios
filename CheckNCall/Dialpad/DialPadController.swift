//
//  DialPadController.swift
//  CheckNCall
//
//  Created by sudhama on 06/12/18.
//  Copyright © 2018 Muzenly. All rights reserved.
//

import UIKit

class DialPadController: UIViewController {
  
  var userIsTyping: Bool = false
  
  @IBOutlet weak var callButton: UIButton!
  
  @IBOutlet weak var phoneNumberDisplay: UITextField!
  
  @IBAction func callBtnPressed(_ sender: UIButton) {
    if let textCurrentlyInDisplay = phoneNumberDisplay!.text {
      if textCurrentlyInDisplay != "" {
          UIApplication.shared.open(NSURL(string: "tel://" + textCurrentlyInDisplay)! as URL, options: [:], completionHandler: nil)
      }
    }
  }
  
  @IBAction func touchDigit(_ sender: UIButton) {
    let digit: String = sender.currentTitle!
    if userIsTyping {
      let textCurrentlyInDisplay = phoneNumberDisplay!.text!
      phoneNumberDisplay!.text = textCurrentlyInDisplay + digit
    } else {
      phoneNumberDisplay!.text = digit
      userIsTyping = true
    }
  }
  
  @IBAction func backBtnClicked(_ sender: UIButton) {
    let textCurrentlyInDisplay = phoneNumberDisplay!.text!
    if textCurrentlyInDisplay.count != 0 {
      let newStr = textCurrentlyInDisplay[0..<textCurrentlyInDisplay.count - 1]
      phoneNumberDisplay!.text = newStr
    }
    
  }
  
  override func viewDidLoad() {
    callButton.layer.cornerRadius = 0.5 * callButton.bounds.size.width
    callButton.backgroundColor = .green
    
  }
  
}


extension String {
  subscript (bounds: CountableClosedRange<Int>) -> String {
    let start = index(startIndex, offsetBy: bounds.lowerBound)
    let end = index(startIndex, offsetBy: bounds.upperBound)
    return String(self[start...end])
  }
  
  subscript (bounds: CountableRange<Int>) -> String {
    let start = index(startIndex, offsetBy: bounds.lowerBound)
    let end = index(startIndex, offsetBy: bounds.upperBound)
    return String(self[start..<end])
  }
}
