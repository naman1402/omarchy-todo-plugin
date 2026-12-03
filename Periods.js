function start(date, tab) {
    const first = new Date(date.getFullYear(), date.getMonth(), date.getDate(), 12)
    if (tab === 1)
        first.setDate(first.getDate() - (first.getDay() + 6) % 7)
    if (tab === 2)
        first.setDate(1)
    return first
}

function move(date, tab, step) {
    const next = start(date, tab)
    if (tab === 2)
        next.setMonth(next.getMonth() + step)
    else
        next.setDate(next.getDate() + step * (tab === 1 ? 7 : 1))
    return next
}

function key(date, tab) {
    const day = start(date, tab)
    const month = String(day.getMonth() + 1).padStart(2, "0")
    const number = String(day.getDate()).padStart(2, "0")
    return ["daily", "weekly", "monthly"][tab] + ":" + day.getFullYear() + "-" + month + "-" + number
}

function canMoveDaily(date, today, step) {
    return key(move(date, 0, step), 1) === key(today, 1)
}
