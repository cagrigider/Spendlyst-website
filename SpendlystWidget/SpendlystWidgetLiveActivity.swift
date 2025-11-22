//
//  SpendlystWidgetLiveActivity.swift
//  SpendlystWidget
//
//  Created by Gider, Cagri on 21.11.2025.
//

import ActivityKit
import WidgetKit
import SwiftUI

struct SpendlystWidgetAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        // Dynamic stateful properties about your activity go here!
        var emoji: String
    }

    // Fixed non-changing properties about your activity go here!
    var name: String
}

struct SpendlystWidgetLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: SpendlystWidgetAttributes.self) { context in
            // Lock screen/banner UI goes here
            VStack {
                Text("Hello \(context.state.emoji)")
            }
            .activityBackgroundTint(Color.cyan)
            .activitySystemActionForegroundColor(Color.black)

        } dynamicIsland: { context in
            DynamicIsland {
                // Expanded UI goes here.  Compose the expanded UI through
                // various regions, like leading/trailing/center/bottom
                DynamicIslandExpandedRegion(.leading) {
                    Text("Leading")
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text("Trailing")
                }
                DynamicIslandExpandedRegion(.bottom) {
                    Text("Bottom \(context.state.emoji)")
                    // more content
                }
            } compactLeading: {
                Text("L")
            } compactTrailing: {
                Text("T \(context.state.emoji)")
            } minimal: {
                Text(context.state.emoji)
            }
            .widgetURL(URL(string: "http://www.apple.com"))
            .keylineTint(Color.red)
        }
    }
}

extension SpendlystWidgetAttributes {
    fileprivate static var preview: SpendlystWidgetAttributes {
        SpendlystWidgetAttributes(name: "World")
    }
}

extension SpendlystWidgetAttributes.ContentState {
    fileprivate static var smiley: SpendlystWidgetAttributes.ContentState {
        SpendlystWidgetAttributes.ContentState(emoji: "😀")
     }
     
     fileprivate static var starEyes: SpendlystWidgetAttributes.ContentState {
         SpendlystWidgetAttributes.ContentState(emoji: "🤩")
     }
}

#Preview("Notification", as: .content, using: SpendlystWidgetAttributes.preview) {
   SpendlystWidgetLiveActivity()
} contentStates: {
    SpendlystWidgetAttributes.ContentState.smiley
    SpendlystWidgetAttributes.ContentState.starEyes
}
