//
//  AppetizerIDAdd.swift
//  Appetizers
//
//  Created by Alfred Carra on 9/3/25.
//

import SwiftUI

struct MealAddButton: View {
    let title: Text
    var body: some View {
        title
            .font(.title3)
            .fontWeight(.semibold)
            .frame(width:260, height:50)
            .foregroundColor(.white)
            .background(Color(.brandPrimary))
            .cornerRadius(10)
    }
}

#Preview {
    MealAddButton(title: Text("Title"))
}
