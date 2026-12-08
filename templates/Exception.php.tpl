<?php

namespace {{namespace}}\Exceptions;

use Fooino\Core\Enums\LogLevel;
use Fooino\Core\Exceptions\FooinoException;

/**
 * The code range is {{range}}
 */
class {{class}}Exception extends FooinoException
{
    protected $message = 'msg.{{messageKey}}';

    protected $code = {{firstCode}};

    protected LogLevel $level = LogLevel::ERROR;

    /**
     * Describe the condition that triggers this code
     */
    final public function _{{firstCode}}(): static
    {
        return $this
            ->setMessage('msg.{{messageKey}}')
            ->setCode({{firstCode}})
            ->error()
            ->setHttpStatusCode(500)
            ->shouldReport();
    }
}
