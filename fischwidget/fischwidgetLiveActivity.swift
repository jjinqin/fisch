//
//  fischwidgetLiveActivity.swift
//  fischwidget
//
//  Created by jody on 25/06/26.
//

import ActivityKit
import WidgetKit
import SwiftUI

struct fischwidgetAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        // Dynamic stateful properties about your activity go here!
        var emoji: String
    }

    // Fixed non-changing properties about your activity go here!
    var name: String
}

struct fischwidgetLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: fischwidgetAttributes.self) { context in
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

extension fischwidgetAttributes {
    fileprivate static var preview: fischwidgetAttributes {
        fischwidgetAttributes(name: "World")
    }
}

extension fischwidgetAttributes.ContentState {
    fileprivate static var smiley: fischwidgetAttributes.ContentState {
        fischwidgetAttributes.ContentState(emoji: "😀")
     }
     
     fileprivate static var starEyes: fischwidgetAttributes.ContentState {
         fischwidgetAttributes.ContentState(emoji: "🤩")
     }
}

#Preview("Notification", as: .content, using: fischwidgetAttributes.preview) {
   fischwidgetLiveActivity()
} contentStates: {
    fischwidgetAttributes.ContentState.smiley
    fischwidgetAttributes.ContentState.starEyes
}
