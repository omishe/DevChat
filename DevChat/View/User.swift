//
//  User.swift
//  DevChat
//
//  Created by Omishe Hernandez on 10/06/26.
//

import UIKit

struct User {
    
    private var _firstName: String
    private var _uid: String
    
    var uid:String {
        return _uid
    }
    
    var firstName: String {
        return _firstName
    }
    
    init( uid: String, firstName: String) {
        self._uid = uid
        self._firstName = firstName
    }
}
