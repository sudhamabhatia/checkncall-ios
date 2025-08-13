//
//  XMPPUtils.swift
//  CheckNCall
//
//  Created by sudhama on 16/12/18.
//  Copyright © 2018 Muzenly. All rights reserved.
//

import Foundation
import XMPPFramework

func getForm(fields:[String:String], formType:String!) -> DDXMLElement{
  let formRoot:DDXMLElement = DDXMLElement(name: "x", xmlns: "jabber:x:data")
  formRoot.addAttribute(withName: "type", stringValue: "submit")
  
  if formType != nil{
    let fieldElement:DDXMLElement = DDXMLElement(name: "field")
    fieldElement.addAttribute(withName: "var", stringValue: "FORM_TYPE")
    fieldElement.addAttribute(withName: "type", stringValue: "hidden")
    let valueElement:DDXMLElement = DDXMLElement(name: "value", stringValue: formType)
    fieldElement.addChild(valueElement)
    formRoot.addChild(fieldElement)
  }
  
  for field:String in fields.keys{
    let fieldElement:DDXMLElement = DDXMLElement(name: "field")
    fieldElement.addAttribute(withName: "var", stringValue: field)
    let valueElement:DDXMLElement = DDXMLElement(name: "value", stringValue: fields[field])
    fieldElement.addChild(valueElement)
    formRoot.addChild(fieldElement)
  }
  
  return formRoot
}
