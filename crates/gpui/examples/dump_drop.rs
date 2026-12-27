//! Fork only: shows and prints the files dropped on the window.

#[path = "example_support/fonts.rs"]
mod example_support;

use gpui::{
    App, Bounds, Context, ExternalPaths, Window, WindowBounds, WindowOptions, div, point,
    prelude::*, px, rgb, size,
};
use gpui_platform::application;

struct DumpDrop {
    lines: Vec<String>,
}

impl Render for DumpDrop {
    fn render(&mut self, _: &mut Window, cx: &mut Context<Self>) -> impl IntoElement {
        div()
            .id("target")
            .size_full()
            .p_4()
            .flex()
            .flex_col()
            .gap_2()
            .bg(rgb(0xffffff))
            .text_color(rgb(0x202020))
            .on_drop(cx.listener(|this, dropped: &ExternalPaths, _, cx| {
                let paths = dropped.paths();
                let missing: Vec<_> = paths.iter().filter(|path| !path.exists()).collect();
                this.lines = vec![format!("GPUI got {} files", paths.len())];
                if let Some(last) = paths.last() {
                    this.lines.push(format!("Last: {}", last.display()));
                }
                this.lines
                    .push(format!("Paths that don't exist: {}", missing.len()));
                for path in missing {
                    this.lines.push(path.display().to_string());
                }
                println!("DROP {}", this.lines.join(" | "));
                cx.notify();
            }))
            .children(self.lines.clone())
    }
}

fn main() {
    application().run(|cx: &mut App| {
        if !example_support::load_fonts(cx) {
            return;
        }
        let bounds = Bounds::new(point(px(20.), px(60.)), size(px(620.), px(300.)));
        cx.open_window(
            WindowOptions {
                window_bounds: Some(WindowBounds::Windowed(bounds)),
                app_id: Some("dump-drop".into()),
                ..Default::default()
            },
            |_, cx| {
                cx.new(|_| DumpDrop {
                    lines: vec!["Drop files here".into()],
                })
            },
        )
        .detach_and_log_err(cx);
        cx.activate(true);
    });
}
