local PhoneNoop = {}

function PhoneNoop.sendMessage(_from, _to, _message)
    return false, 'phone adapter not configured'
end

function PhoneNoop.sendMail(_to, _subject, _content)
    return false, 'phone adapter not configured'
end

return PhoneNoop
