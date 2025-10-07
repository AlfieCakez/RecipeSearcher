//
//  MealDetailView.swift
//  Appetizers
//
//  Created by Alfred Carra on 9/3/25.
//

import SwiftUI

struct MealDetailView: View {
    
    @EnvironmentObject var myList: MyList
    
    let meal: Meal
    @Binding var isShowingDetailView : Bool
    
    
    var body: some View {
        
        VStack {
            AppetizerRemoteImage(urlString: meal.imageURL)
                .aspectRatio(contentMode: .fit)
                .frame(width:320, height: 225)
            
            MealAndPrep(meal: meal)
            Spacer()
            Button{
                
                myList.add(meal)
                isShowingDetailView = false // crashes preview when clicked. Okay>?
            }
            label: {
                MealAddButton(title: Text("Add to your List"))
            }
            .padding()
        }
        .frame(width:300, height: 525)
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(radius: 40)
        .overlay(Button {
            isShowingDetailView = false
        }label: {
            XMark()
        }, alignment: .topTrailing)
    }
}

#Preview {
    MealDetailView(meal: MockData.sampleMeal, isShowingDetailView: .constant(false))
}

struct MealAndPrep: View {
    
    let meal: Meal
    
    var body: some View {
        VStack(spacing:20) {
            Text(meal.name)
                .font(.title2)
                .fontWeight(.semibold)
            
            ScrollView{
                Text(meal.instructions)
                    .multilineTextAlignment(.center)
                    .font(.body)
            }
        }
    }
}
