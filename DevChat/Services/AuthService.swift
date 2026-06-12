//
//  AuthService.swift
//  DevChat
//
//  Created by Omishe Hernandez on 09/06/26.
//

import Foundation
import FirebaseAuth

typealias Completion = (_ errMsg: String?, _ data: Any?) -> Void

class AuthService {
    
    private static let _instance = AuthService()
    
    static var instance: AuthService {
        return _instance
    }
    
    func login(email: String, password: String, onComplete: Completion?){
        Auth.auth().signIn(withEmail: email, password: password) { [weak self] authResult, error in
            
                if error != nil {
                    if let error = error as NSError? {
                        
                        print("OMISHE: Invalid credential \(error.code)")
                        if error.code == AuthErrorCode.userNotFound.rawValue
                            || error.code == AuthErrorCode.invalidCredential.rawValue{
                            
                            print("OMISHE: User not found!")
                            
                            Auth.auth().createUser(withEmail: email, password: password ) { (authResult, error) in
                                
                                if error != nil {
                                    // Show error to user
                                    self!.handleFirebaseError(error: error! as NSError, onComplete: onComplete)
                                } else {
                                    if authResult?.user.uid != nil {
                                        
                                        DataService.instance.saveUser(uid: (authResult?.user.uid)!)
                                        // Sign in
                                        Auth.auth().signIn(withEmail: email, password: password){ (authResult, error) in
                                            if error != nil {
                                                // Show error to user
                                                self!.handleFirebaseError(error: error! as NSError, onComplete: onComplete)
                                            } else {
                                                // We have successfully logged in
                                                onComplete?(nil, authResult?.user)
                                            }
                                        }
                                    }
                                }
                            }
                        } else {
                            print("OMISHE: No logró loguearse!!")
                            // Handle all other errors
                            self!.handleFirebaseError(error: error as NSError, onComplete: onComplete)
                        }
                    } else {
                        // Succesfully logged in
                        onComplete?(nil, authResult?.user)
                    }
            }
        }
    }
    
    func handleFirebaseError(error: NSError, onComplete: Completion?){
        
        //print(error.debugDescription)
        
        
        if let errorCode = AuthErrorCode(rawValue: error.code){
            
            print("OMISHE: Maneja un error! \(errorCode)")
            
            switch errorCode {
            case AuthErrorCode.invalidCredential:
                onComplete?("OMISHE: Invalid IDP token or requestUri", nil)
                break
            case AuthErrorCode.userNotFound:
                onComplete?("OMISHE: Invalid email address", nil)
                break
            case AuthErrorCode.wrongPassword:
                onComplete?("OMISHE: Invalid password", nil)
                break
            case AuthErrorCode.emailAlreadyInUse, AuthErrorCode.accountExistsWithDifferentCredential:
                onComplete?("OMISHE: Could not create account, email already in use", nil)
                break
            default:
                onComplete?("OMISHE: There was a problem authenticating. Try again.", nil)
            }
        }
    }
}
