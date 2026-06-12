//
//  UserCell.swift
//  DevChat
//
//  Created by Omishe Hernandez on 10/06/26.
//

import UIKit

class UserCell: UITableViewCell {
    
    @IBOutlet weak var firstNameLbl: UILabel!

    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        setCheckMark(selected: false)
    }
    
    func updateUI(user: User){
        firstNameLbl.text = user.firstName
        print("User name: \(user.firstName)")
    }

    func setCheckMark(selected: Bool){
        
        let imageStr = selected ? "messageindicatorchecked1" : "messageindicator1"
        self.accessoryView = UIImageView(image: UIImage(named: imageStr))
    }

}
