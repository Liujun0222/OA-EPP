"""F-S-021 提交版本历史页面

路由：/versions?assignment_id=X
功能：
- 展示指定作业的提交版本历史（最新在前）
- 最新版本标注为「评阅版本」
- 支持查看和下载历史版本文件
- 允许重新提交（若作业开放 resubmit）
"""

try:
    import reflex as rx
except Exception:
    rx = None

versions_page = None

if rx is not None:
    from oaepp.states.submission import SubmissionState

    # ═════════════════════════════════════════════════════════════════════
    #  子组件
    # ═════════════════════════════════════════════════════════════════════

    def _version_status_badge(version: dict):
        """版本状态标签：评阅版本 / 待批改 / 已批改 / 已发回 / 迟交"""
        is_latest = version.get("is_latest", False)
        is_late = version.get("is_late", False)
        grading_status = version.get("grading_status", "pending")

        if is_latest:
            return rx.badge(
                "评阅版本",
                color_scheme="green",
                variant="solid",
            )

        _color_map = {
            "pending": "gray",
            "graded": "blue",
            "returned": "purple",
        }
        _label_map = {
            "pending": "待批改",
            "graded": "已批改",
            "returned": "已发回",
        }

        badges = [
            rx.badge(
                _label_map.get(grading_status, grading_status),
                color_scheme=_color_map.get(grading_status, "gray"),
                variant="soft",
            ),
        ]

        if is_late:
            badges.append(
                rx.badge("迟交", color_scheme="orange", variant="soft", margin_left="2")
            )

        return rx.hstack(*badges, spacing="2")

    def _version_row(version: dict):
        """单条版本记录行。"""
        return rx.tr(
            rx.td(rx.text(f"v{version.get('version_no', '-')}", weight="bold")),
            rx.td(rx.text(_format_time(version.get("submitted_at", "")))),
            rx.td(_version_status_badge(version)),
            rx.td(
                rx.hstack(
                    rx.cond(
                        version.get("file_url", "") != "",
                        rx.link(
                            rx.button("下载", size="1", color_scheme="blue"),
                            href=version.get("file_url", ""),
                            is_external=True,
                        ),
                        rx.text("—", color="gray"),
                    ),
                    rx.cond(
                        version.get("text_content", "") != "",
                        rx.text(
                            _truncate(version.get("text_content", ""), 60),
                            color="gray",
                            size="1",
                            max_width="200px",
                            overflow="hidden",
                        ),
                    ),
                    spacing="2",
                    align="center",
                ),
            ),
        )

    def _resubmit_form():
        """重新提交表单。"""
        return rx.box(
            rx.vstack(
                rx.divider(),
                rx.heading("提交新版本", size="4"),
                rx.text(
                    "文本内容（可选）",
                    size="2",
                    color="gray",
                ),
                rx.text_area(
                    placeholder="请输入提交说明或文本内容…",
                    value=SubmissionState.form_text_content,
                    on_change=SubmissionState.set_form_text_content,
                    width="100%",
                    min_height="100px",
                ),
                rx.text(
                    "文件链接（可选，支持 PDF / DOCX / ZIP / 代码文件）",
                    size="2",
                    color="gray",
                ),
                rx.input(
                    placeholder="https://example.com/file.pdf",
                    value=SubmissionState.form_file_url,
                    on_change=SubmissionState.set_form_file_url,
                    width="100%",
                ),
                rx.hstack(
                    rx.button(
                        "提交新版本",
                        color_scheme="green",
                        on_click=SubmissionState.handle_submit,
                    ),
                    rx.cond(
                        SubmissionState.submit_message != "",
                        rx.box(
                            rx.text(
                                SubmissionState.submit_message,
                                size="2",
                                weight="medium",
                            ),
                            padding="6px 12px",
                            background="#f0fdf4",
                            border_radius="6px",
                        ),
                    ),
                    spacing="4",
                    align="center",
                ),
                spacing="3",
                width="100%",
                align="stretch",
            ),
            padding="16px",
            background="#fafafa",
            border_radius="8px",
            border="1px solid #e5e7eb",
            margin_top="16px",
        )

    # ═════════════════════════════════════════════════════════════════════
    #  主页面
    # ═════════════════════════════════════════════════════════════════════

    def versions_page():
        """提交版本历史页面。

        路由：/versions?assignment_id=X

        功能：
        - 版本历史列表（最新版本标注「评阅版本」）
        - 历史版本文件下载
        - 重新提交表单（需作业允许 resubmit）
        """
        return rx.container(
            rx.vstack(
                # 页面标题
                rx.hstack(
                    rx.heading("提交版本历史", size="6"),
                    rx.spacer(),
                    rx.link(
                        rx.button("← 返回作业列表", size="1", variant="soft"),
                        href="/assignments",
                    ),
                    width="100%",
                    align="center",
                ),

                # 作业信息
                rx.box(
                    rx.hstack(
                        rx.text("作业:", color="gray", weight="medium"),
                        rx.text(
                            rx.cond(
                                SubmissionState.current_assignment_title != "",
                                SubmissionState.current_assignment_title,
                                "请从作业列表进入此页面",
                            ),
                            weight="bold",
                        ),
                        rx.cond(
                            SubmissionState.allow_resubmit,
                            rx.badge("允许重交", color_scheme="green", variant="soft"),
                            rx.badge("禁止重交", color_scheme="red", variant="soft"),
                        ),
                        spacing="3",
                        align="center",
                    ),
                    padding="12px 16px",
                    background="#f8fafc",
                    border_radius="8px",
                    border="1px solid #e2e8f0",
                ),

                # 加载中提示
                rx.cond(
                    SubmissionState.is_loading,
                    rx.center(
                        rx.text("正在加载版本历史…", color="gray"),
                        padding="12px",
                    ),
                ),

                # 版本历史表格
                rx.cond(
                    SubmissionState.versions.length() > 0,
                    rx.box(
                        rx.text(
                            f"共 {SubmissionState.versions.length()} 个版本",
                            size="2",
                            color="gray",
                            weight="medium",
                        ),
                        rx.table_container(
                            rx.table(
                                rx.thead(
                                    rx.tr(
                                        rx.th("版本"),
                                        rx.th("提交时间"),
                                        rx.th("状态"),
                                        rx.th("内容 / 操作"),
                                    ),
                                ),
                                rx.tbody(
                                    rx.foreach(SubmissionState.versions, _version_row),
                                ),
                                width="100%",
                            ),
                        ),
                        width="100%",
                    ),
                    rx.cond(
                        SubmissionState.is_loading,
                        rx.center(),  # 加载中，已在上面显示
                        rx.center(
                            rx.text("暂无提交记录", color="gray", size="2"),
                            padding="24px",
                        ),
                    ),
                ),

                # 重新提交表单（仅在允许重交时显示）
                rx.cond(
                    SubmissionState.allow_resubmit,
                    _resubmit_form(),
                ),

                spacing="4",
                width="100%",
                align="stretch",
            ),
            max_width="960px",
            width="100%",
            padding="24px",
            on_mount=SubmissionState.load_from_route,
        )


# ═════════════════════════════════════════════════════════════════════
#  辅助函数
# ═════════════════════════════════════════════════════════════════════

def _format_time(ts: str) -> str:
    """格式化时间戳为可读格式。"""
    if not ts:
        return "—"
    try:
        # 尝试解析 ISO 格式
        if "T" in ts:
            dt_part = ts.split("T")[0]
            time_part = ts.split("T")[1].split(".")[0][:5] if "." in ts.split("T")[1] else ts.split("T")[1][:5]
            return f"{dt_part} {time_part}"
        if " " in ts:
            parts = ts.split(" ")
            return f"{parts[0]} {parts[1][:5]}" if len(parts) > 1 else ts[:16]
        return ts[:16]
    except Exception:
        return ts[:16]


def _truncate(text: str, max_len: int = 60) -> str:
    """截断文本，超出部分用省略号表示。"""
    if not text:
        return ""
    if len(text) <= max_len:
        return text
    return text[:max_len] + "…"
